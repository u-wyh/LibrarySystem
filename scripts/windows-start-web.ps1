$ErrorActionPreference = 'Stop'

. "$PSScriptRoot\windows-env.ps1"

Set-Location $ProjectRoot
mvn "-Dmaven.repo.local=$env:MAVEN_LOCAL_REPO" org.apache.tomcat.maven:tomcat7-maven-plugin:2.2:run -DskipTests
exit $LASTEXITCODE
