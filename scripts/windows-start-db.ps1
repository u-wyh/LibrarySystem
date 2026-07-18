. "$PSScriptRoot\windows-env.ps1"

$WslDistro = 'Ubuntu-22.04'
$GaussEnv = @(
    'GAUSSHOME=/usr/opengauss',
    'LD_LIBRARY_PATH=/usr/opengauss/lib',
    'PATH=/usr/opengauss/bin:/usr/bin:/bin',
    'GS_CLUSTER_NAME=dbCluster',
    'GAUSSLOG=/var/lib/opengauss/log'
)
$DataDir = '/var/lib/opengauss/data'

$status = & wsl.exe -d $WslDistro -u opengauss -- env @GaussEnv gs_ctl status -D $DataDir 2>&1
if ($LASTEXITCODE -ne 0) {
    & wsl.exe -d $WslDistro -u opengauss -- env @GaussEnv gs_ctl start -D $DataDir -o '-p 7654 -h 0.0.0.0'
}

& wsl.exe -d $WslDistro -- sh -lc "ss -ltn | grep ':7654 '"
