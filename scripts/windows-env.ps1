$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$DevTools = Join-Path $ProjectRoot '.devtools'

$env:JAVA_HOME = Join-Path $DevTools 'jdk-11.0.28+6'
$env:MAVEN_HOME = Join-Path $DevTools 'apache-maven-3.9.6'
$env:PG_HOME = Join-Path $DevTools 'pgsql'
$env:MAVEN_LOCAL_REPO = Join-Path $DevTools 'm2-repository'

$env:Path = @(
    (Join-Path $env:JAVA_HOME 'bin')
    (Join-Path $env:MAVEN_HOME 'bin')
    (Join-Path $env:PG_HOME 'bin')
    $env:Path
) -join ';'

$env:PGHOST = '127.0.0.1'
$env:PGPORT = '7654'
$env:PGUSER = 'postgres'
$env:PGCLIENTENCODING = 'UTF8'
