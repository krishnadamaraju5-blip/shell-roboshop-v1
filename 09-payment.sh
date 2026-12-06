#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
domain_name="daws92s.cloud"
script_dir="$(dirname "$(realpath "$0")")"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"


if [ $user_id -ne 0 ]; then
    echo "Please run the script with administrative priveleges"
    exit 1
fi

timestamp(){
     date "+%F %T"
}

validate(){
    if [ $1 -ne 0 ]; then
    echo -e "$(timestamp) [ERROR] ${2}.....${R}failed${N}" | tee -a $logs_file
    exit 1
    else
    echo -e "$(timestamp) [INFO] ${2}.....${Y}success${N}" | tee -a $logs_file
    fi
}

mkdir -p $logs_folder 

echo "$(timestamp) [INFO] ====Script Started Execution======" | tee -a $logs_file

dnf install python3.14 python3.14-pip -y &>>$logs_file
validate $? "Installing python 3.14"

id roboshop
if [ $? -ne 0 ]; then
useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
validate $? "Creating App user"
else
echo -e "$(timestamp) [INFO] User already exists ${Y}SKIPPING${N}" | tee -a $logs_file
fi

rm -rf /app
validate $? "Removing Old Code"

mkdir -p /app
validate $? "Creating new folder"

curl -L -o /tmp/payment.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/payment-v4.zip &>>$logs_file
validate $? "Downloading the code"

cd /app
unzip /tmp/payment.zip &>>$logs_file
validate $? "Unzipping the code"

python3.14 -m venv /app/.venv &>>$logs_file
validate $? "Creating Virtual environment"

/app/.venv/bin/pip install -r requirements.txt &>>$logs_file
validate $? "Installing dependencies"

sed -i "s/DOMAIN_NAME/$domain_name/g" "$script_dir/payment.service"
cp "$script_dir/payment.service" "/etc/systemd/system/payment.service"

systemctl daemon-reload &>>$logs_file
systemctl enable payment &>>$logs_file
systemctl restart payment &>>$logs_file
validate $? "Restarting/Starting payment" &>> $logs_file


echo "$(timestamp) Scirpt Completed execution at $SECONDS" 
echo "$(timestamp) [INFO] ====Script Completed Execution====" | tee -a $logs_file

