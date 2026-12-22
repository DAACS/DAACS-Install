#!/bin/bash

# ./DAACS-Install-Defaults - folder for default .env files
source "$current_dir/instance_helpers/web.sh"
source "$current_dir/instance_helpers/webserver-helpers.sh"
source "$current_dir/instance_helpers/mongo.sh"
source "$current_dir/instance_helpers/qserver.sh"
source "$current_dir/instance_helpers/nginx.sh"
source "$current_dir/instance_helpers/backup.sh"
source "$current_dir/instance_helpers/redis.sh"
source "$current_dir/instance_helpers/basic.sh"
source "$current_dir/instance_helpers/sso.sh"
source "$current_dir/instance_helpers/ldap.sh"
source "$current_dir/instance_helpers/moodle.sh"
source "$current_dir/instance_helpers/mysql.sh"

: '
1 - Pick instance type to create

    1: DAACS-Website
    2: DAACS-Qserver
    3: DAACS-Nginx
    4: DAACS-Backup 
    5: DAACS-Redis
    6: DAACS-Mongo
    7: DAACS-Webserver
    8: DAACS-Shibboleth
    9: DAACS-OpenLDAP
    10: DAACS-Moodle
    11: DAACS-Mysql

2 - Type envirmoment type to create
3 - Enter base path for install of DAACS
'

read -p "
Pick instance type to create

    1 - DAACS-Website
    2 - DAACS-Qserver
    3 - DAACS-Nginx
    4 - DAACS-Backup 
    5 - DAACS-Redis
    6 - DAACS-Mongo
    7 - Create MongoDB 
    8 - Create Shibboleth IDP
    9 - Create OpenLDAP
    10 - DAACS-Moodle
    11 - DAACS-Mysql
Select instance type to create: " instance_type
environment_type=$(ask_read_question_or_try_again "Environment type (dev, qa, prod, etc, etc): " true)
install_env_path=$(ask_read_question_or_try_again "Enter base path for install of DAACS env files (Leave blank to use default path): " false)

install_root=""

if [ "$install_env_path" = "" ]; then
    install_root=$current_dir
    install_env_path="$install_root/DAACS-Install-Defaults"
fi

case "$instance_type" in
"1") 


    # #check to see if nginx is running if not exit 0 because we need nginx to run 
    if  test $(docker ps --filter "name=nginx-proxy" | wc -l) -le 1 
    then
        echo "NGINX not running..."
    fi 

    web_instance_helper "$instance_type" "$install_env_path" "$environment_type" "$install_root"

;;

"2") 

    qserver_instance_helper "$instance_type" "$install_env_path" "$environment_type" "$install_root"

;;


"3") 

    create_nginx_instance_helper "$instance_type" "$install_env_path" "$environment_type" "$install_root"

;;


"4") 

    backup_instance_helper "$instance_type" "$install_env_path" "$environment_type" "$install_root"

;;


"5") 

    redis_instance_helper "$instance_type" "$install_env_path" "$environment_type" "$install_root"
;;

"6") 

    mongo_instance_helper "$instance_type" "$install_env_path" "$environment_type" "$install_root"
;;

"7")
    
    add_mongo_database_to_instance 

;;

"8")
    sso_instance_helper "$instance_type" "$install_env_path" "$environment_type" "$install_root"

;;

"9")
    ldap_instance_helper "$instance_type" "$install_env_path" "$environment_type" "$install_root"

;;

"10") 

    moodle_instance_helper "$instance_type" "$install_env_path" "$environment_type" "$install_root"
;;
"11") 

    mysql_instance_helper "$instance_type" "$install_env_path" "$environment_type" "$install_root"
;;
*)
    echo "Invalid option"
;;
esac

