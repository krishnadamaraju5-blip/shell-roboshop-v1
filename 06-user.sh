#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
domain_name="daws92s.cloud"
script_dir="$(dirname "$(realpath "$0")")"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
B="\e[34m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
    echo "Please run the script with administrative privileges"
    exit 1
fi
timestamp(){
    date "+%F %T"
}

validate(){
    if [ $1 -ne 0 ]; then
    echo -e "$(timestamp) [ERROR] ${2}........${R}failed${N}" | tee -a $logs_file
    exit 1
    else
    echo -e "$(timestamp) [INFO] ${2}.......${G}success${N}" | tee -a $logs_file
    fi
}
mkdir -p $logs_folder

echo "$(timestamp) [INFO] =====Script Started Execution======" | tee -a $logs_file

dnf module disable nodejs -y &>> $logs_file
dnf module enable nodejs:24 -y &>> $logs_file
dnf install nodejs -y &>> $logs_file 
validate $? "Installing nodejs"

id roboshop &>> $logs_file
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
    validate $? "Creating Application user"
else
    echo -e "$(timestamp) [INFO] Application user already exist.....${Y}SKIPPING${N}"  
fi

rm -rf /app &>> $logs_file
validate $? "Removing Old file"

mkdir -p /app &>> $logs_file
validate $? "Creating app directory"

curl -L -o /tmp/user.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/user-v4.zip &>> $logs_file
validate $? "Downloading the code"

cd /app
unzip /tmp/user.zip &>> $logs_file
validate $? "Unzipping the Code"

npm install &>> $logs_file
validate $? "Installing dependencies"


sed -i "s/DOMAIN_NAME/$domain_name/g" "$script_dir/user.service" &>> $logs_file


cp "$script_dir/user.service" "/etc/systemd/system/user.service" &>> $logs_file

systemctl daemon-reload  &>> $logs_file
systemctl enable user  &>> $logs_file
systemctl start user &>> $logs_file
validate $? "Starting and enabling user"

systemctl restart user &>> $logs_file
validate $? "Restarting user"

echo "$(timestamp) [INFO] Script completed at $SECONDS" 
echo "$(timestamp) [INFO] ====Script Completed Execution=====" | tee -a $logs_file

