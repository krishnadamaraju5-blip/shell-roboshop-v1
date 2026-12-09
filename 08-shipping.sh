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
    echo -e "$(timestamp) [INFO] ${2}......${G}success${N}" | tee -a $logs_file
    fi
}
mkdir -p $logs_folder

echo "$(timestamp) [INFO] ====Script Started Execution=====" | tee -a $logs_file

dnf module enable maven:3.9 -y &>> $logs_file
validate $? "Enabling maven"

dnf install maven java-25-openjdk-devel -y &>> $logs_file
validate $? "Installing maven"

alternatives --set java "/usr/lib/jvm/java-25-openjdk/bin/java"
validate $? "Setting java 25 as default java version"

echo "export JAVA_HOME=$(dirname $(dirname $(readlink -f /usr/bin/java)))" > /etc/profile.d/java.sh
source /etc/profile.d/java.sh
echo $JAVA_HOME
validate $? "Setting JAVA_HOME for maven"

id roboshop &>> $logs_file
if [ $? -ne 0 ]; then
useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
validate $? "Creating System user"
else
echo -e "$(timestamp) [INFO] User already exists ${Y}SKIPPING${N}" | tee -a $logs_file
fi

rm -rf /app
validate $? "Removing old Code"

mkdir /app
validate $? "Creating new directory"

curl -L -o /tmp/shipping.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/shipping-v4.zip &>> $logs_file
validate $? "Downloading the code"

cd /app
unzip /tmp/shipping.zip &>> $logs_file
validate $? "Unzipping the Code"

mvn clean package &>> $logs_file
validate $? "Installing dependencies"

mv target/shipping.jar shipping.jar &>> $logs_file
validate $? "Moving shipping.jar file"

dnf install mysql -y &>> $logs_file
validate $? "Installing mysql server client"

sed -i "s/DOMAIN_NAME/$domain_name/g" "$script_dir/shipping.service"
cp "$script_dir/shipping.service" "/etc/systemd/system/shipping.service"

count=$(mysql -h "mysql.$domain_name" -u root -pRoboShop@1 -N -B -e "SELECT COUNT(*) FROM cities.cities;" 2>> $logs_file )
if [ -z "$count" ] || [ "$count" -eq 0 ]; then
    mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 < /app/db/master-data.sql 
    validate $? "Loading shipping data"
else
    echo "$(timestamp) [INFO] Master already loaded ${Y}SKIPPING${N}" | tee -a $logs_file
fi

mysql -h mysql.$domain_name -uroot -pRoboShop@1 < /app/db/app-user.sql
validate $? "Creating App user"

systemctl daemon-reload &>> $logs_file
systemctl enable shipping &>> $logs_file
systemctl restart shipping &>> $logs_file
validate $? "Restarting/Starting Shipping service"

echo "$(timestamp) ====Scricpt Completed execution at $SECONDS"
echo "$(timestamp) [INFO] ===Script Completed Execution====="  | tee -a $logs_file
 

