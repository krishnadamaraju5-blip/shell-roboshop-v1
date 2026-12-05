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
    echo -e "$(timestamp) [ERROR] ${2}......${R}failed${N}" | tee -a $logs_file
    exit 1
    else
    echo -e "$(timestamp) [INFO] ${2}.......${G}success${N}" | tee -a $logs_file
    fi
}
mkdir -p $logs_folder

echo "Script started execution at $SECONDS" &>> $logs_file
echo "$(timestamp) [INFO] =====Script started Execution=====" &>> $logs_file

dnf module disable nodejs -y &>> $logs_file
dnf module enable nodejs:24 -y &>> $logs_file
dnf install nodejs -y &>> $logs_file

id roboshop 
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
    validate $? "Creating system user"
else
    echo -e "$(timestamp) [INFO] User already exists ${Y}SKIPPING${N}" &>> $logs_file
fi

rm -rf /app
validate $? "Removing old code"

mkdir -p /app 
validate $? "Creating the directory"

curl -L -o /tmp/cart.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/cart-v4.zip &>> $logs_file
validate $? "Downloading the code"

cd /app
unzip /tmp/cart.zip &>> $logs_file
validate $? "Unzipping the code"

npm install &>> $logs_file
validate $? "Installing dependencies"

sed -i "s/DOMAIN_NAME/$domain_name/g" "$script_dir/cart.service"
cp "$script_dir/cart.service" "/etc/systemd/system/cart.service"

systemctl daemon-reload &>> $logs_file
systemctl enable cart &>> $logs_file
systemctl start cart &>> $logs_file

echo "$(timestamp) [INFO] Script Completed execution at $SECONDS"
echo "$(timestamp) ====Script Completed Execution====" | tee -a $logs_file
