. "$PSScriptRoot\windows-env.ps1"

Set-Location $ProjectRoot
& "$PSScriptRoot\windows-start-db.ps1"

$WslDistro = 'Ubuntu-22.04'
$GaussEnv = @(
    'GAUSSHOME=/usr/opengauss',
    'LD_LIBRARY_PATH=/usr/opengauss/lib',
    'PATH=/usr/opengauss/bin:/usr/bin:/bin',
    'GS_CLUSTER_NAME=dbCluster',
    'GAUSSLOG=/var/lib/opengauss/log'
)
$ProjectRootWsl = (& wsl.exe -d $WslDistro -- wslpath -a $ProjectRoot.Path).Trim()

$roleExists = (& wsl.exe -d $WslDistro -u opengauss -- env @GaussEnv gsql -p 7654 -d postgres -U opengauss -Atqc "SELECT 1 FROM pg_roles WHERE rolname='library_app'").Trim()
if ($roleExists -ne '1') {
    & wsl.exe -d $WslDistro -u opengauss -- env @GaussEnv gsql -p 7654 -d postgres -U opengauss -c "CREATE USER library_app WITH PASSWORD 'LibraryApp_2026'"
}

$dbExists = (& wsl.exe -d $WslDistro -u opengauss -- env @GaussEnv gsql -p 7654 -d postgres -U opengauss -Atqc "SELECT 1 FROM pg_database WHERE datname='library_system'").Trim()
if ($dbExists -ne '1') {
    & wsl.exe -d $WslDistro -u opengauss -- env @GaussEnv gsql -p 7654 -d postgres -U opengauss -c "CREATE DATABASE library_system"
}

& wsl.exe -d $WslDistro -u opengauss -- env @GaussEnv gsql -p 7654 -d library_system -U opengauss -f "$ProjectRootWsl/library_opengauss.sql"
& wsl.exe -d $WslDistro -u opengauss -- sh -lc "cd '$ProjectRootWsl/src/main/resources/sql' && env GAUSSHOME=/usr/opengauss LD_LIBRARY_PATH=/usr/opengauss/lib PATH=/usr/opengauss/bin:/usr/bin:/bin GS_CLUSTER_NAME=dbCluster GAUSSLOG=/var/lib/opengauss/log gsql -p 7654 -d library_system -U opengauss -f migration_v2.sql"

& wsl.exe -d $WslDistro -u opengauss -- env @GaussEnv gsql -p 7654 -d library_system -U opengauss `
    -c "GRANT CONNECT ON DATABASE library_system TO library_app" `
    -c "GRANT USAGE ON SCHEMA public TO library_app" `
    -c "GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO library_app" `
    -c "GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO library_app" `
    -c "ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO library_app" `
    -c "ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO library_app"
