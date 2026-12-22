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
    new_or_update=$(ask_read_question_or_try_again "(NW)New Moodle or (UW) Update Moodle: " true)
  

    case "$new_or_update" in
    "NM") 
        create_new_mysql_instance 
    ;;

    *)
        echo "Invalid option"
    ;;
    esac
}



create_new_mysql_instance() {

# cd  /home/moo/DAACS-Install/DAACS-Install-Defaults/DAACS-Moodle/docker && docker build -t daacs-moodle -f /home/moo/DAACS-Install/DAACS-Install-Defaults/DAACS-Moodle/docker/Docker-moodle .


    MYSQL_SERVER_IMAGE_NAME=$(get_moodel_image_name $environment_type)
    MYSQL_SERVER_BUILD_FILE_NAME=$(get_moodel_build_file $environment_type)
    mysql_files_to="$install_env_path/${instance_type_defintion}/docker/${MYSQL_SERVER_BUILD_FILE_NAME}"

    create_image "$mysql_files_to" "$MYSQL_SERVER_IMAGE_NAME" "$install_env_path/${instance_type_defintion}/docker/" 

    printf "\nCREATING MYSQL instance....\n"
 
    env_to_create=$(get_env_files_for_editing $instance_type $install_env_path $environment_type)
    environment_type_defintion=$(get_env_type_definition "$environment_type")
    instance_type_defintion=$(get_instance_type_definition "$instance_type")
    root_dest="$install_root/new-env-setups"
    absolute_dir="$root_dest/$install_folder_destination/$environment_type_defintion/$environment_type_defintion-"
    mysql_service_name=$(ask_for_docker_service_and_check "Enter name for mysql service : " )

    instance_home_folder="$root_dest/$install_folder_destination"

    # Create env files for install
    create_directory_if_it_does_exsist "$instance_home_folder/docker/"

    run_fillout_program_new "$env_to_create" "$instance_home_folder" "$environment_type_defintion"



}
