#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
B="\e[34m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
    echo "Please run the script with admin access"
    exit 1
fi

mkdir -p $logs_folder

timestamp(){
    date "+%F %T"
}

validate(){
    if [ $1 -ne 0 ]; then
    echo -e "$(timestamp) [ERROR] ${2}....${R}failed${N}" | tee -a $logs_file
    exit 1
    else
    echo -e "$(timestamp) [INFO]  ${2}.....${G}success${N}" | tee -a $logs_file
}

echo "$(timestamp) [INFO]  =====Script Started Execution====="

dnf module disable nodejs -y &>> $logs_file
validate $? "Disable nodejs"

dnf module enable nodejs:24 -y &>> $logs_file
validate $? "Enable nodejs"

dnf install nodejs -y &>> $logs_file
validate $? "Installing Nodejs"

node -v | tee -a $logs_file
