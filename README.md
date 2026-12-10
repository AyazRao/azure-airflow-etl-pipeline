# 🛠️ Azure-Based ETL Data Pipeline with Apache Airflow

This project demonstrates an end-to-end **ETL pipeline** built for a **low-memory Azure VM** using **Apache Airflow**, **Azure Blob Storage**, and **Azure SQL Database**.

It’s designed as a **portfolio project** to showcase skills in Data Engineering, Python, Airflow orchestration, and Azure services.

## 📌 Table of Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Technologies Used](#technologies-used)
- [Folder Structure](#folder-structure)
- [Setup Instructions](#setup-instructions)
- [DAG and Scripts](#dag-and-scripts)
- [Running the Pipeline](#running-the-pipeline)
- [Output and Logs](#output-and-logs)
- [Screenshots](#screenshots)
- [License](#license)

## Project Overview

This ETL pipeline extracts sales data from **Azure Blob Storage**, transforms it using **pandas**, and loads it into an **Azure SQL Database**.

The orchestration is handled by **Apache Airflow** running on an Azure VM with **minimal resources (1 vCPU, 1GB RAM)**.

## Folder Structure

```
airflow/
│
├── dags/
│   └── etl_pipeline.py
│
├── scripts/
│   ├── extract_data.py
│   ├── transform_data.py
│   └── load_to_sql.py
│
├── data/
│   └── processed/
│       └── clean_superstore.csv
│
├── logs/
└── airflow.cfg
```

## Architecture

```
         Azure Blob Storage
               |
               ▼
         extract_data.py
               |
               ▼
       transform_data.py
               |
               ▼
          clean_superstore.csv
               |
               ▼
         load_to_sql.py
               |
               ▼
     Azure SQL Database (retailsalesdb)

 Orchestrated by:
 Apache Airflow (on Azure VM)
```

## Technologies Used

- Python 3.11
- Apache Airflow
- Azure Blob Storage
- Azure SQL Database
- Azure Virtual Machine (Linux B1s)
- pyenv & virtualenv
- pandas, sqlalchemy, pyodbc

## CI and infrastructure

GitHub Actions (`.github/workflows/ci.yml`) runs Ruff and pytest on every push. The tests check required columns, row counts, and the `Total` calculation (`Sales * Quantity`).

`infra/` contains a Terraform configuration for the storage account, the private `retail` container, and a small Linux VM (`Standard_B1s`). Supply your own Azure login, storage account name, and SSH public key. Do not commit Terraform state or private keys.

## Setup Instructions

### 🔹 Azure VM Setup (Linux B1s)

1. Create a resource group and VM with at least:
   - Ubuntu 22.04
   - 1 vCPU, 1GB RAM
   - A public IP
   - Port **22 (SSH)** open only to your own IP
   - Do not open port **8080** to the internet. Reach the Airflow UI through an SSH tunnel.

2. SSH into the VM:
   ```bash
   ssh azureuser@<your-vm-ip>
   ```

### 🔹 Install Python & Airflow with pyenv

```bash
# Install pyenv
curl https://pyenv.run | bash

# Load pyenv in .bashrc
export PATH="$HOME/.pyenv/bin:$PATH"
eval "$(pyenv init -)"
eval "$(pyenv virtualenv-init -)"

# Install Python
pyenv install 3.11.9
pyenv virtualenv 3.11.9 airflow-venv
pyenv activate airflow-venv

# Install Airflow
pip install --upgrade pip
pip install "apache-airflow[celery,postgres,azure]" --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-2.8.1/constraints-3.11.txt"
```

### 🔹 Initialize Airflow & Tune

```bash
airflow db init

# (Optional) Create Admin User
airflow users create --username admin --firstname Ayaz --lastname Rao --role Admin --email ayazrao07@gmail.com --password <choose-a-strong-password>

# Run tuning script (already included)
bash ~/tune_airflow_config.sh
```

## DAG and Scripts

### `etl_pipeline.py` (DAG)

Schedules and runs the 3 Python scripts:

```python
start = PythonOperator(task_id="extract", python_callable=extract_data)
middle = PythonOperator(task_id="transform", python_callable=transform_data)
end = PythonOperator(task_id="load", python_callable=load_to_sql)

start >> middle >> end
```

### `extract_data.py`

- Connects to Azure Blob Storage using `azure-storage-blob`
- Downloads a `.csv` file into `data/raw/`

### `transform_data.py`

- Cleans and filters the CSV using `pandas`
- Saves as `clean_superstore.csv` in `data/processed/`

### `load_to_sql.py`

- Uses `sqlalchemy` or `pyodbc` to connect to Azure SQL Database
- Loads cleaned data into the `sales_data` table

## Running the Pipeline

### Webserver

```bash
airflow webserver --port 8080
```

### Scheduler (in a second terminal)

```bash
airflow scheduler
```

From your own machine, tunnel the UI instead of publishing it:

```bash
ssh -L 8080:localhost:8080 azureuser@<your-vm-ip>
```

Then visit `http://localhost:8080`.

Log in with the username and password you created. Do not leave a default password such as `admin` in place.

## Output and Logs

From your **local terminal**, run:

```bash
# Create folders
mkdir -p airflow_project/scripts airflow_project/dags airflow_project/data airflow_project/logs

# Download scripts
scp azureuser@<your-vm-ip>:~/airflow/scripts/*.py airflow_project/scripts/
scp azureuser@<your-vm-ip>:~/airflow/dags/etl_pipeline.py airflow_project/dags/
scp azureuser@<your-vm-ip>:~/airflow/data/processed/clean_superstore.csv airflow_project/data/
scp -r azureuser@<your-vm-ip>:~/airflow/logs airflow_project/logs/
```

## Screenshots

- ![Airflow UI](snapshots/DAG.png)
- ![Airflow UI](snapshots/etl_graph.png)
- ![Airflow UI](snapshots/extract_data.png)
- ![Airflow UI](snapshots/load_data.png)
- ![Airflow UI](snapshots/trasnform_data.png)
- ![Architechture_Diagram](snapshots/architecture_diagrams.png)

## License

MIT License. Use and modify freely. Credit appreciated.

## Contact

Built by **Ayaz Rao**  
📧 ayazrao07@gmail.com
🌐 [LinkedIn or GitHub profile link](https://www.linkedin.com/in/ayazrao/)
