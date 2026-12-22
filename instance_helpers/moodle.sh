#!/bin/bash
source "$current_dir/instance_helpers/basic.sh"


: '
Comments

'



Q_SERVER_NETWORK_NAME="myNetwork"

moodle_instance_helper(){



    instance_type="${1}"
    install_env_path="${2}"
    environment_type="${3}"
    install_root="${4}"

    printf "\nMoodle instance....\n"

    base_path_folder_destination=$(ask_read_question_or_try_again "Enter absolute path destination for install of DAACS: " true)
    install_folder_destination=$(ask_read_question_or_try_again "Enter folder destination for install of DAACS: " true)
    # web_server_path=$(ask_read_question_or_try_again "Enter folder name for install of DAACS web server (Relative to install path): " false)
    new_or_update=$(ask_read_question_or_try_again "(NW)New Moodle or (UW) Update Moodle: " true)
  

    case "$new_or_update" in
    "NM") 
        create_new_moodle_instance 
    ;;

    *)
        echo "Invalid option"
    ;;
    esac
}


create_new_moodle_instance() {

# cd  /home/moo/DAACS-Install/DAACS-Install-Defaults/DAACS-Moodle/docker && docker build -t daacs-moodle -f /home/moo/DAACS-Install/DAACS-Install-Defaults/DAACS-Moodle/docker/Docker-moodle .


    MOODLE_SERVER_IMAGE_NAME=$(get_moodel_image_name $environment_type)
    MOODLE_SERVER_BUILD_FILE_NAME=$(get_moodel_build_file $environment_type)
    moodle_files_to="$install_env_path/${instance_type_defintion}/docker/${MOODLE_SERVER_BUILD_FILE_NAME}"

    create_image "$moodle_files_to" "$MOODLE_SERVER_IMAGE_NAME" "$install_env_path/${instance_type_defintion}/docker/" 

    printf "\nCREATING Moodle instance....\n"
 
    env_to_create=$(get_env_files_for_editing $instance_type $install_env_path $environment_type)
    environment_type_defintion=$(get_env_type_definition "$environment_type")
    instance_type_defintion=$(get_instance_type_definition "$instance_type")
    root_dest="$install_root/new-env-setups"
    absolute_dir="$root_dest/$install_folder_destination/$environment_type_defintion/$environment_type_defintion-"
    mysql_service_name=$(ask_for_docker_service_and_check "Enter name for mysql service : " )
    moodle_service_name=$(ask_for_docker_service_and_check "Enter name for moodle service : " )


    # https://download.moodle.org/download.php/direct/stable503/moodle-5.3.2.zip
    # https://download.moodle.org/download.php/direct/stable503/moodle-5.3.2.zip.sha256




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

    # MOODLE_SERVER_BUILD_FILE_NAME=$(get_moodel_build_file $environment_type)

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