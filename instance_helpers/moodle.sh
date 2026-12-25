#!/bin/bash
source "$current_dir/instance_helpers/basic.sh"


: '
Comments

'



Q_SERVER_NETWORK_NAME="myNetwork"
MOODLE_VERSION="5.3.2"

moodle_instance_helper(){



    instance_type="${1}"
    install_env_path="${2}"
    environment_type="${3}"
    install_root="${4}"

    printf "\nMoodle instance....\n"

    base_path_folder_destination=$(ask_read_question_or_try_again "Enter absolute path destination for install of DAACS: " true)
    install_folder_destination=$(ask_read_question_or_try_again "Enter folder destination for install of DAACS: " true)
    # web_server_path=$(ask_read_question_or_try_again "Enter folder name for install of DAACS web server (Relative to install path): " false)
    new_or_update=$(ask_read_question_or_try_again "(NM)New Moodle or (UM) Update Moodle: " true)
  

    case "$new_or_update" in
    "NM") 
        create_new_moodle_instance 
    ;;
    "UM") 
        update_moodle_instance 
    ;;
    *)
        echo "Invalid option"
    ;;
    esac
}


create_new_moodle_instance() {

# cd  /home/moo/DAACS-Install/DAACS-Install-Defaults/DAACS-Moodle/docker && docker build -t daacs-moodle -f /home/moo/DAACS-Install/DAACS-Install-Defaults/DAACS-Moodle/docker/build-files/Docker-moodle-dev .


    # MOODLE_SERVER_IMAGE_NAME=$(get_moodel_image_name $environment_type)
    # MOODLE_SERVER_BUILD_FILE_NAME=$(get_moodel_build_file $environment_type)
    # moodle_files_to="$install_env_path/${instance_type_defintion}/docker/${MOODLE_SERVER_BUILD_FILE_NAME}"

    # create_image "$moodle_files_to" "$MOODLE_SERVER_IMAGE_NAME" "$install_env_path/${instance_type_defintion}/docker/" 

    printf "\nCREATING Moodle instance....\n"
 
    env_to_create=$(get_env_files_for_editing $instance_type $install_env_path $environment_type)
    environment_type_defintion=$(get_env_type_definition "$environment_type")
    instance_type_defintion=$(get_instance_type_definition "$instance_type")
    root_dest="$install_root/new-env-setups"
    absolute_dir="$root_dest/$install_folder_destination/$environment_type_defintion/$environment_type_defintion-"
    mysql_service_name=$(ask_read_question_or_try_again "Enter mysql service: " false)
    mysql_database_name=$(ask_read_question_or_try_again "Enter mysql database: " false)
    # mysql_service_name=$(ask_for_docker_service_and_check "Enter name for mysql service : " )
    moodle_service_name=$(ask_for_docker_service_and_check "Enter name for moodle service : " )




    moodle_docker_directory="$root_dest/$install_folder_destination/docker/"
    create_directory_if_it_does_exsist "$moodle_docker_directory"
    create_directory_if_it_does_exsist "$base_path_folder_destination/$install_folder_destination"


    instance_home_folder="$root_dest/$install_folder_destination"
    # run_fillout_program_new "$env_to_create" "$instance_home_folder" "$environment_type_defintion"

    docker_file=$(get_moodle_docker_filename "$environment_type_defintion")

    moodle_docker_file_to=$(write_service_subsititions_to_docker_file "$instance_type_defintion" "$install_folder_destination" "$install_env_path" "$environment_type_defintion" "s/#moodle_service_name/$moodle_service_name/g ;" $docker_file)

    env_moodle_file="${absolute_dir}moodle"

    virtual_host=$(get_environment_value_from_file_by_env_name "${env_moodle_file}" "VIRTUAL_HOST")
    letsencrypt_host=""
    actual_PWD="MOODLE_DIRECTORY=$base_path_folder_destination/$install_folder_destination"
    if [ $environment_type_defintion = "env-prod" ]; then
        # letsencrypt_host_value=$(get_env_value $virtual_host)
        # letsencrypt_host="LETSENCRYPT_HOST=$letsencrypt_host_value"
        letsencrypt_host=$(get_environment_value_from_file_by_env_name "${env_moodle_file}" "LETSENCRYPT_HOST")

    fi
    
    absolute_env_dir="$root_dest/$mysql_service_name/$environment_type_defintion/$environment_type_defintion-"
    absolute_database_dir="$root_dest/$mysql_service_name/databases/$mysql_database_name/"
    
    env_dir_db="ENV_MYSQL_DB=$absolute_database_dir"
    env_dir_mysql="ENV_MYSQL_DIR=$absolute_env_dir"
    # write_mongo_config_file "$absolute_dir" "$database_instance_type_defintion" "$mongo_folder" "$mongo_database_directory" "$install_folder_destination"

    # #check checksum 256 code $install_root

    data=$(does_file_exsist $current_dir/DAACS-Install-Defaults/$instance_type_defintion/docker/moodle-installs/moodle-$MOODLE_VERSION.zip)
    if [ $data = false ]; then
        # download_file "$install_root/DAACS-Install-Defaults/DAACS-Moodle/docker/moodle-installs/moodle-$MOODLE_VERSION.zip.sha256" "https://download.moodle.org/download.php/direct/stable503/moodle-$MOODLE_VERSION.zip.sha256" 
        download_file "$install_root/DAACS-Install-Defaults/$instance_type_defintion/docker/moodle-installs/moodle-$MOODLE_VERSION.zip" "https://download.moodle.org/download.php/direct/stable503/moodle-$MOODLE_VERSION.zip" 

    fi 

    unzip_=$(cd $install_root/DAACS-Install-Defaults/$instance_type_defintion/docker/moodle-installs/ && unzip moodle-$MOODLE_VERSION.zip -d $base_path_folder_destination/$install_folder_destination )
    
    create_directory_if_it_does_exsist "$base_path_folder_destination/$install_folder_destination/moodledata"
    update_permissions=$(chown root:root "$base_path_folder_destination/$install_folder_destination/moodledata" && chmod 777 "$base_path_folder_destination/$install_folder_destination/moodledata")

    env_string="${env_dir_mysql} ${virtual_host} ${letsencrypt_host} ${actual_PWD} ${env_dir_db}"
    run_docker_with_envs "$moodle_docker_file_to" "$env_string"


}


update_moodle_instance() {

    env_to_create=$(get_env_files_for_editing $instance_type $install_env_path $environment_type)
    environment_type_defintion=$(get_env_type_definition "$environment_type")
    instance_type_defintion=$(get_instance_type_definition "$instance_type")
    root_dest="$install_root/new-env-setups"
    absolute_dir="$root_dest/$install_folder_destination/$environment_type_defintion/$environment_type_defintion-"
    mysql_service_name=$(ask_read_question_or_try_again "Enter mysql service: " false)
    mysql_database_name=$(ask_read_question_or_try_again "Enter mysql database: " false)
    # mysql_service_name=$(ask_for_docker_service_and_check "Enter name for mysql service : " )
    moodle_service_name=$(ask_read_question_or_try_again "Enter name for moodle service : " false)

     env_moodle_file="${absolute_dir}moodle"

    virtual_host=$(get_environment_value_from_file_by_env_name "${env_moodle_file}" "VIRTUAL_HOST")
    letsencrypt_host=""
    actual_PWD="MOODLE_DIRECTORY=$base_path_folder_destination/$install_folder_destination"
    
    if [ $environment_type_defintion = "env-prod" ]; then
        # letsencrypt_host_value=$(get_env_value $virtual_host)
        # letsencrypt_host="LETSENCRYPT_HOST=$letsencrypt_host_value"
        letsencrypt_host=$(get_environment_value_from_file_by_env_name "${env_moodle_file}" "LETSENCRYPT_HOST")

    fi
    
    absolute_env_dir="$root_dest/$mysql_service_name/$environment_type_defintion/$environment_type_defintion-"
    absolute_database_dir="$root_dest/$mysql_service_name/databases/$mysql_database_name/"
    
    env_dir_db="ENV_MYSQL_DB=$absolute_database_dir"
    env_dir_mysql="ENV_MYSQL_DIR=$absolute_env_dir"
    
    docker_file=$(get_moodle_docker_filename "$environment_type_defintion")
    moodle_docker_file_to=$(generate_docker_file_path "to" "$install_folder_destination" "$docker_file" "$install_env_path" "$instance_type_defintion" )

    env_string="${env_dir_mysql} ${virtual_host} ${letsencrypt_host} ${actual_PWD} ${env_dir_db}"
    run_docker_with_envs "$moodle_docker_file_to" "$env_string" true  "$moodle_service_name"

}

get_mysql_database(){


    mongo_folder=$(ask_read_question_or_try_again "Enter mongo folder: " false)
    mongo_database_directory=$(ask_read_question_or_try_again "Enter database directory name: " true)
    absolute_database_dir="$root_dest/$mongo_folder/databases/$mongo_database_directory/"
    absolute_env_dir="$root_dest/$mongo_folder/$environment_type_defintion/$environment_type_defintion-"

    env_oauth_file="${absolute_database_dir}oauth"
    env_webserver_mongo_file="${absolute_database_dir}webserver-mongo"
    env_mongo_file_db="${absolute_env_dir}webserver-mongo"

    mongo_container_name=$(get_environment_value_from_file_by_env_name "${env_mongo_file_db}" "MONGODB_CONTAINER_NAME")
    mongo_port=$(get_environment_value_from_file_by_env_name "${env_mongo_file_db}" "MONGODB_MAPPED_PORT")

    mongo_username=$(get_environment_value_from_file_by_env_name "${env_webserver_mongo_file}" "MONGO_USERNAME")
    mongo_password=$(get_environment_value_from_file_by_env_name "${env_webserver_mongo_file}" "MONGO_PASSWORD")
    mongo_database_name=$(get_environment_value_from_file_by_env_name "${env_webserver_mongo_file}" "MONGODB_DATABASE_NAME")

    api_client_id=$(get_environment_value_from_file_by_env_name "${env_oauth_file}" "API_CLIENT_ID")

    #todo - add if IS_SSL=true or IS_SSL=false
    #Creates database config file so we dont have to do this manually when we update
    write_mongo_config_file "$absolute_dir" "$database_instance_type_defintion" "$mongo_folder" "$mongo_database_directory" "$install_folder_destination"
}

get_moodle_docker_filename(){
    return_file=""
    case "$environment_type_defintion" in
    "env-dev") 
        return_file="Docker-Moodle.dev.yml"
    ;;
    "env-prod") 
        return_file="Docker-Moodle.prod.yml"
    ;;
    *)
        echo "Invalid instance option"
        exit -1
    ;;
    esac
    echo "$return_file"
}



get_moodel_image_name(){


    case "${1}" in
        "dev") 
            build_file="daacs-moodle-dev"
        ;;
        "prod") 
            build_file="daacs-moodle-prod"
        ;;
        *)
            echo "Invalid moodle type"
            exit -1
        ;;
    esac

    echo $build_file
}

get_moodel_build_file(){


    case "${1}" in
        "dev") 
            build_file="Docker-moodle-dev"
        ;;
        "prod") 
            build_file="Docker-moodle-prod"
        ;;
        *)
            echo "Invalid moodle type"
            exit -1
        ;;
    esac

    echo $build_file
}