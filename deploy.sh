#!/bin/bash

# server (domain or IP)
SSH_HOST=""
# server project directory path (/home/user/project)
DIR_PATH=""
# systemd service (myapp.service)
SERVICE=""
# install dependencies command (venv && pip install, npm install etc.)
INSTALL_DEPENDENCIES_COMMAND=""

# AVAILABLE FLAGS:
# -j: start live journalctl
# -d: use INSTALL_DEPENDENCIES_COMMAND


# PROCESS FLAGS
set -e
FOLLOW_LOGS=false
while getopts "j" opt; do
  case $opt in
    j)
      FOLLOW_LOGS=true
      ;;
    \?)
      echo "Invalid option: -$OPTARG" >&2
      exit 1
      ;;
  esac
done

INSTALL_DEPENDENCIES=false
while getopts "d" opt; do
  case $opt in
    j)
      INSTALL_DEPENDENCIES=true
      ;;
    \?)
      echo "Invalid option: -$OPTARG" >&2
      exit 1
      ;;
  esac
done

# PROCESS COMMANDS
if [ "$FOLLOW_LOGS" = true ]; then
  LOG_COMMAND="&& echo -e \"\033[1;33m[SERVER-INFO] Service logs\033[0m\" && journalctl -u $SERVICE -f"
else
  LOG_COMMAND=""
fi
if [ "$INSTALL_DEPENDENCIES" = true ]; then
  DEPENDENCIES_COMMAND="&& $INSTALL_DEPENDENCIES_COMMAND && echo -e \"\033[1;32m[SERVER-OK] Dependencies installed\033[0m\" &&"
else
  DEPENDENCIES_COMMAND=""
fi

# PROCESS
git add . > /dev/null

git commit -m "upd" > /dev/null
echo -e "\033[1;32m[OK] Commited\033[0m"

git push > /dev/null
echo -e "\033[1;32m[OK] Pushed\033[0m"

ssh -t $SSH_HOST "
    cd $DIR_PATH && 
    git pull > /dev/null && 
    echo -e \"\033[1;32m[SERVER-OK] Pulled\033[0m\" $DEPENDENCIES_COMMAND &&
    systemctl restart $SERVICE && 
    echo -e \"\033[1;32m[SERVER-OK] Service restarted\033[0m\" $LOG_COMMAND
"

# author: rtxdiv (github.com/rtxdiv)
