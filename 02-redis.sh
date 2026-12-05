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
    echo "Please run the script with sudo access"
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
    else
    echo -e "$(timestamp) [INFO] ${2}.....${G}success${N}" | tee -a $logs_file
    fi

}

echo "$(timestamp) [INFO] ====Script Started execution =====" | tee -a $logs_file

dnf module disable redis -y &>> $logs_file
validate $? "Disabling redis"

dnf module enable redis:7 -y &>> $logs_file
validate $? "Enabling Redis"

dnf install redis -y &>> $logs_file
validate $? "Installing Redis"

sed -i -e 's/^bind 127.0.0.1/bind 0.0.0.0/' -e 's/^protected-mode yes/protected-mode no/' /etc/redis/redis.conf

systemctl enable redis &>> $logs_file
validate $? "Enabling redis"

systemctl start redis &>> $logs_file
validate $? "Starting redis service"

systemctl status redis &>> $logs_file
validate $? "Status of Redis"


ss -lntp | grep 6379

redis-cli ping

echo "$(timestamp) [INFO] Script Completed in $SECONDS"
echo "$(timestamp) [INFO] ====Script Completed Execution====" | tee -a $logs_file
