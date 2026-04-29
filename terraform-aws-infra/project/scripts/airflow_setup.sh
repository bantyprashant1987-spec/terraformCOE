#!/bin/bash
# Airflow Setup Script
# This script is executed on EC2 instance startup

set -e

AIRFLOW_PORT=${airflow_port}
AIRFLOW_HOME="/opt/airflow"

echo "========================================="
echo "Installing and starting Airflow"
echo "========================================="
echo "Port: $AIRFLOW_PORT"
echo "Home: $AIRFLOW_HOME"

# Update system
yum update -y
yum install -y python3 python3-pip git

# Create airflow user
useradd -m -d /home/airflow airflow || true

# Create Airflow home directory
mkdir -p $AIRFLOW_HOME
chown -R airflow:airflow $AIRFLOW_HOME

# Install Airflow
pip3 install --upgrade pip
pip3 install apache-airflow==2.7.0 apache-airflow-providers-amazon

# Initialize Airflow database
sudo -u airflow AIRFLOW_HOME=$AIRFLOW_HOME airflow db init

# Create admin user (username: admin, password: admin)
# IMPORTANT: Change password in production!
sudo -u airflow AIRFLOW_HOME=$AIRFLOW_HOME airflow users create \
  --username admin \
  --firstname Admin \
  --lastname User \
  --role Admin \
  --email admin@example.com \
  --password admin || true

# Create systemd service
cat > /etc/systemd/system/airflow-webserver.service <<EOF
[Unit]
Description=Airflow Webserver
After=network.target

[Service]
Type=simple
User=airflow
Group=airflow
WorkingDirectory=$AIRFLOW_HOME
ExecStart=/usr/local/bin/airflow webserver -p $AIRFLOW_PORT
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# Start Airflow
systemctl daemon-reload
systemctl enable airflow-webserver
systemctl start airflow-webserver

echo "========================================="
echo "Airflow is starting on port $AIRFLOW_PORT"
echo "Web UI: http://localhost:$AIRFLOW_PORT"
echo "Username: admin"
echo "Password: admin"
echo "========================================="

# Log completion
echo "Setup completed at $(date)" >> /var/log/airflow-setup.log
