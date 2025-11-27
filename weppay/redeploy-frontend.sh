#!/bin/bash
set -e

###########################################
# VALIDATE ARGUMENTS
###########################################

if [ "$#" -ne 3 ]; then
  echo "Usage: $0 <admin|client|both> <git_username> <git_password>"
  exit 1
fi

DEPLOY_TARGET="$1"
GIT_USER="$2"
GIT_PASS="$3"

###########################################
# CONFIGURATION
###########################################

BASE_API_URL="https://api.weppay.co.in"
WORKDIR="/home/weppay"
INSTALL_DIR="/opt/weppay"

ADMIN_REPO="https://$GIT_USER:$GIT_PASS@gitlab.com/weppay/development/weppay-admin.git"
CLIENT_REPO="https://$GIT_USER:$GIT_PASS@gitlab.com/weppay/development/weppay-client.git"

echo "============== FRONTEND DEPLOYMENT STARTED =============="

cd $WORKDIR
rm -rf weppay-admin weppay-client

###########################################
# FUNCTION: DEPLOY ADMIN
###########################################
deploy_admin() {
  echo "-------- DEPLOYING ADMIN --------"

  git clone "$ADMIN_REPO" weppay-admin
  cd weppay-admin

  echo "VITE_API_BASE_URL=\"$BASE_API_URL\"" > .env

  npm install
  npm run build

  rm -rf $INSTALL_DIR/admin/*
  cp -r dist/* $INSTALL_DIR/admin/

  cd $WORKDIR
  echo "-------- ADMIN DEPLOYED --------"
}

###########################################
# FUNCTION: DEPLOY CLIENT
###########################################
deploy_client() {
  echo "-------- DEPLOYING CLIENT --------"

  git clone "$CLIENT_REPO" weppay-client
  cd weppay-client

  echo "VITE_API_BASE_URL=\"$BASE_API_URL\"" > .env

  npm install
  npm run build

  rm -rf $INSTALL_DIR/client/*
  cp -r dist/* $INSTALL_DIR/client/

  cd $WORKDIR
  echo "-------- CLIENT DEPLOYED --------"
}

###########################################
# EXECUTION BASED ON ARGUMENT
###########################################

case "$DEPLOY_TARGET" in
  admin)
    deploy_admin
    ;;
  client)
    deploy_client
    ;;
  both)
    deploy_admin
    deploy_client
    ;;
  *)
    echo "Invalid option! Choose: admin | client | both"
    exit 1
    ;;
esac

###########################################
# CLEANUP & NGINX RELOAD
###########################################

rm -rf weppay-admin weppay-client

echo "Reloading NGINX..."
systemctl reload nginx

echo "============== DEPLOYMENT FINISHED SUCCESSFULLY =============="

