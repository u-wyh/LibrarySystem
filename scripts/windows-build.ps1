$ErrorActionPreference = "Stop"

. "$PSScriptRoot\windows-env.ps1"

Set-Location $ProjectRoot
mvn "-Dmaven.repo.local=$env:MAVEN_LOCAL_REPO" clean package -DskipTests
exit $LASTEXITCODE
