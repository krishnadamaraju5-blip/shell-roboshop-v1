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
    echo "Please run the script with administrative access"
    exit 1
fi

mkdir -p $logs_folder

timestamp(){
    date "+%F %T"
}

validate(){
    if [ $1 -ne 0 ]; then
    echo -e "$(timestamp) [ERROR] ${2}.....${R}failed${N}" | tee -a $logs_file
    exit 1
    echo -e "$(timestamp) [INFO] ${2}....${G}success${N}"  | tee -a $logs_file
    fi
}

echo "$(timestamp) [INFO]  ==== Script Started Execution====" | tee -a $logs_file

cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo &>> $logs_file
validate $? "Copying configuration file"

dnf install erlang rabbitmq-server -y &>> $logs_file
validate $? "Installing Rabbitmq-server"

systemctl enable rabbitmq-server &>> $logs_file
validate $? "Enabling rabbitmq-server"

systemctl start rabbitmq-server &>> $logs_file
validate $? "Start Rabbitmq-server"

rabbitmqctl list_users | grep -qw "roboshop"
if [ $? -ne 0 ]; then
    rabbitmqctl add_user roboshop roboshop123 &>> $logs_file
    validate $? "Creating RabbitMQ user for Roboshop"
else
    echo -e "$(timestamp) [INFO] RabbitMQ user already exists....${Y}SKIPPING${N}"
fi

rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*" &>> $logs_file
validate $? "Setting permissions for Rabbitmq user"

echo "$(timestamp) [INFO] Script Completed in $SECONDS"
echo "$(timestamp) [INFO] ===Script Completed execution===="


