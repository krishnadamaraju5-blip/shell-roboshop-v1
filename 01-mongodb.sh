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
    echo "Please run the script with administrative privileges"
    exit 1
fi

 mkdir -p $logs_folder 

 timestamp(){
    date "+%F %T"
 }



 validate(){
    if [ $1 -ne 0 ]; then
        echo -e "${2}.....${R}failed${N}" | tee -a $logs_file
        exit 1
    else
        echo -e "${2}.....${G}success${N}" | tee -a $logs_file
    fi  
 }
echo "$(timestamp) [INFO] ====Script Started execution===="
cp mongo.repo /etc/yum.repos.d/mongo.repo &>> $logs_file
validate $? "Copying mongo.repo"

dnf install mongodb-org -y &>> $logs_file
validate $? "Installing mongodb"

systemctl enable mongod &>> $logs_file
validate $? "Enabling Mongodb"

systemctl start mongod &>> $logs_file
validate $? "Starting Mongodb"

sed -i 's/127.0.0.1/0.0.0.0/' /etc/mongod.conf
validate $? "Made changes in /etc/mongod.conf"

systemctl restart mongod &>> $logs_file
validate $? "Restarting mongod service"

systemctl status mongod &>> $logs_file
validate $? "Status of mongod"

ss -lntp | grep 27017 

echo "$(timestamp) [INFO] Script Completed at $SECONDS"
echo "$(timestamp) ===Script Completed Execution====="

