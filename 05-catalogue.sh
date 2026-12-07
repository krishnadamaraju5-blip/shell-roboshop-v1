#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
domain_name="daws92s.cloud"
script_dir=$(dirname "$(realpath "$0")")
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
    fi
}

echo "$(timestamp) [INFO]  =====Script Started Execution====="

dnf module disable nodejs -y &>> $logs_file
validate $? "Disable nodejs"

dnf module enable nodejs:24 -y &>> $logs_file
validate $? "Enable nodejs"

dnf install nodejs -y &>> $logs_file
validate $? "Installing Nodejs"

node -v | tee -a $logs_file

id roboshop
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
    validate $? "Creating system user roboshop"
else
    echo -e "$(timestamp) [INFO] User already exists ${Y}SKIPPING${N}"
fi

rm -rf /app
validate $? "Removing old code"

mkdir -p /app
validate $? "Creating app directory"

curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip &>> $logs_file
validate $? "Downloading the code"

cd /app
unzip /tmp/catalogue.zip &>> $logs_file
validate $? "Unzipping the code"

npm install &>> $logs_file
validate $? "Installing dependencies"

sed -i "s/DOMAIN_NAME/$domain_name/g" "$script_dir/catalogue.service"

cp "$script_dir/catalogue.service" "/etc/systemd/system/catalogue.service"

systemctl daemon-reload &>> $logs_file
systemctl enable catalogue &>> $logs_file
systemctl start catalogue &>> $logs_file
validate $? "Starting and enabling catalogue"


cp "$script_dir/mongo.repo" "/etc/yum.repos.d/mongo.repo" &>> $logs_file
validate $? "Copying mongodb repository"

dnf install mongodb-mongosh -y &>> $logs_file
validate $? "Installing mongodb client"

product_count="mongosh --host mongodb.$domain_name --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()'"

if [ pro -eq 0 ]; then
    mongosh --host "mongodb.$domain_name" </app/db/master-data.js &>> $logs_file
    validate $? "Products loading"
else 
    echo -e "$(timestamp) [INFO] Products already uploaded ${Y}SKIPPING${N}" &>> $logs_file
fi

systemctl restart catalogue &>> $logs_file
validate $? "Restarting Catalogue"

echo "Script completed at $SECONDS" | tee -a  $logs_file 
echo "$(timestamp) [INFO] ====Script Completed execution====="  | tee -a $logs_file

