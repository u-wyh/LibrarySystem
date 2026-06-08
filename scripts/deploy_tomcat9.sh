#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="/var/lib/tomcat9/deploy-backups"
APP_BACKUP_DIR="/var/lib/tomcat9/webapps/backups"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"

export JAVA_HOME="/usr/lib/jvm/java-11-openjdk-amd64"
export PATH="${JAVA_HOME}/bin:${PATH}"

cd "${PROJECT_ROOT}"
mvn clean package -DskipTests

mkdir -p "${BACKUP_DIR}"
if [[ -f /var/lib/tomcat9/webapps/ROOT.war ]]; then
  cp /var/lib/tomcat9/webapps/ROOT.war "${BACKUP_DIR}/ROOT_${TIMESTAMP}.war"
fi

systemctl stop tomcat9
rm -rf /var/lib/tomcat9/webapps/ROOT
mkdir -p "${APP_BACKUP_DIR}"
chown tomcat:tomcat "${APP_BACKUP_DIR}" || true
cp "${PROJECT_ROOT}/target/library.war" /var/lib/tomcat9/webapps/ROOT.war
chown tomcat:tomcat /var/lib/tomcat9/webapps/ROOT.war
systemctl start tomcat9

echo "Tomcat deployed: /var/lib/tomcat9/webapps/ROOT.war"
