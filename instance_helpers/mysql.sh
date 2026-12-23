#!/bin/bash
source "$current_dir/instance_helpers/basic.sh"

: '
Comments

'

Q_SERVER_NETWORK_NAME="myNetwork"

mysql_instance_helper(){


    instance_type="${1}"
    install_env_path="${2}"
    environment_type="${3}"
    install_root="${4}"

    printf "\nMYSQL instance....\n"

    base_path_folder_destination=$(ask_read_question_or_try_again "Enter absolute path destination for install of DAACS: " true)
    install_folder_destination=$(ask_read_question_or_try_again "Enter folder destination for install of DAACS: " true)
    # web_server_path=$(ask_read_question_or_try_again "Enter folder name for install of DAACS web server (Relative to install path): " false)
    new_or_update=$(ask_read_question_or_try_again "(NM)New MySQL or (UM) Update MySQL (c) Create database: " true)
  

    case "$new_or_update" in
    "NM") 
        create_new_mysql_instance 
    ;;

    "c")


        mysql_service=$(ask_read_question_or_try_again "What mongo container name?: " true)
        environment_type_defintion=$(get_env_type_definition "$environment_type")
        root_dest="$install_root/new-env-setups"
        
        add_mysql_database_to_instance "$mysql_service" "$root_dest/$install_folder_destination/" "$environment_type_defintion-"

    ;;
    

    *)
        echo "Invalid option"
    ;;
    esac
}



create_new_mysql_instance() {

    # MYSQL_SERVER_IMAGE_NAME=$(get_moodel_image_name $environment_type)
    # MYSQL_SERVER_BUILD_FILE_NAME=$(get_moodel_build_file $environment_type)
    # mysql_files_to="$install_env_path/${instance_type_defintion}/docker/${MYSQL_SERVER_BUILD_FILE_NAME}"

    # create_image "$mysql_files_to" "$MYSQL_SERVER_IMAGE_NAME" "$install_env_path/${instance_type_defintion}/docker/" 

    printf "\nCREATING MYSQL instance....\n"
 
    env_to_create=$(get_env_files_for_editing $instance_type $install_env_path $environment_type)
    environment_type_defintion=$(get_env_type_definition "$environment_type")
    instance_type_defintion=$(get_instance_type_definition "$instance_type")
    root_dest="$install_root/new-env-setups"
    absolute_dir="$root_dest/$install_folder_destination/$environment_type_defintion/$environment_type_defintion-"
    mysql_service_name=$(ask_for_docker_service_and_check "Enter name for mysql service : " )

    instance_home_folder="$root_dest/$install_folder_destination"
    mysql_docker_directory="$root_dest/$install_folder_destination/docker/"

    # Create env files for install
    create_directory_if_it_does_exsist "$mysql_docker_directory"

    run_fillout_program_new "$env_to_create" "$instance_home_folder" "$environment_type_defintion"
    docker_file="Docker-mysql-dev.yml"


    mysql_docker_file_to=$(write_service_subsititions_to_docker_file "$instance_type_defintion" "$install_folder_destination" "$install_env_path" "$environment_type_defintion" "s/#mysql_service_name/$mysql_service_name/g ;" $docker_file)


    absolute_path_to_path_to_project_directory="$base_path_folder_destination/$install_folder_destination"
    env_mysql_file="${absolute_dir}mysql"

    # full_daacs_install_defaults_path="$install_env_path/$instance_type_defintion"
    # full_daacs_install_defaults_path_to_docker="$full_daacs_install_defaults_path/docker/mongodb"
    # local_path_to_mysql_dir="LOCAL_PATH_TO_MONGODB_DIR=$full_daacs_install_defaults_path_to_docker"

    local_path_to_mysql_dir=""
    folder_start_env="FOLDER_START=$absolute_path_to_path_to_project_directory"
    env_dir="ENV_DIR=$absolute_dir"

    mysql_container_name=$(get_environment_value_from_file_by_env_name "${env_mysql_file}" "MYSQL_CONTAINER_NAME")
    mysql_port=$(get_environment_value_from_file_by_env_name "${env_mysql_file}" "MYSQL_PORT")
    env_string="${local_path_to_mysql_dir} ${folder_start_env} ${env_dir} ${mysql_container_name} ${mysql_port} ${qserver_container_name}"
    run_docker_with_envs "$mysql_docker_file_to" "$env_string"

}



add_mysql_database_to_instance(){

    mysql_service=""
    mong_env_file_dir=""
    should_save_envs_files=true

    if [ $(is_string_length_greater_than_specified "${1}" 0) = true ]; 
        then
        mysql_service="${1}"
    else
        mysql_service=$(ask_read_question_or_try_again "What mongo service name?: " true)
    fi

    # should_mongo_ssl=$(ask_read_question_or_try_again "Should SSL connect : " true)
    MYSQL_DATABASE_NAME=$(ask_read_question_or_try_again "Database name: " true)
    MYSQL_USERNAME=$(ask_read_question_or_try_again "Username: " true)
    MYSQL_PASSWORD=$(ask_read_question_or_try_again "Password: " true)

    if [ $(is_string_length_greater_than_specified "${2}" 0) = true ]; then

        mysql_service_install_dir="${2}/databases"
        create_directory_if_it_does_exsist "$mysql_service_install_dir"
        mong_env_file_dir="${mysql_service_install_dir}/${MYSQL_DATABASE_NAME}/"
        
    fi

    mongo_stuff="MYSQL_DATABASE_NAME=${MYSQL_DATABASE_NAME}\nMYSQL_USERNAME=${MYSQL_USERNAME}\nMYSQL_PASSWORD=${MYSQL_PASSWORD}\nMYSQL_CONTAINER_NAME=${mysql_service}\n"

    if [ "$should_save_envs_files" = true ]; then
        webserver_mongo="$mong_env_file_dir/mysql-db"
        create_directory_if_it_does_exsist "${mong_env_file_dir}"
        touch "$webserver_mongo"
        printf "$mongo_stuff" > "$webserver_mongo"

    fi

    environment_type_defintion=$(get_env_type_definition "$environment_type")
    root_dest="$install_root/new-env-setups"
    absolute_dir="$root_dest/$install_folder_destination/$environment_type_defintion/$environment_type_defintion-"
    env_webserver_mongo_file="${absolute_dir}mysql"
    
    mongo_admin_password=$(get_env_value $(get_environment_value_from_file_by_env_name "${env_webserver_mongo_file}" "MYSQL_ROOT_PASSWORD"))
    mongo_port=$(get_env_value $(get_environment_value_from_file_by_env_name "${env_webserver_mongo_file}" "MYSQL_PORT"))
    
    # mongo_tls=""
    # if [ -n $should_mongo_ssl ]; then
    #     mongo_tls=" --tls --tlsCertificateKeyFile /home/mongodb.pem --tlsCAFile /home/mongodb.crt --tlsAllowInvalidHostnames"
    # fi 

    create_db_command="CREATE DATABASE IF NOT EXISTS $MYSQL_DATABASE_NAME; CREATE USER IF NOT EXISTS '$MYSQL_USERNAME'@'%' IDENTIFIED BY '$MYSQL_PASSWORD'; GRANT ALL ON $MYSQL_DATABASE_NAME.* TO '$MYSQL_USERNAME'@'%';"
    command="docker exec $mysql_service sh -c \"exec mysql -h 127.0.0.1 -P 3306 -u root -p$mongo_admin_password -e \\\"$create_db_command\\\" \" "

    eval "$command"

    pretty_print "${Color_Off}${Green}${MYSQL_DATABASE_NAME}${Color_Off} database added to ${Red}${mysql_service}${Color_Off}."
    
}
