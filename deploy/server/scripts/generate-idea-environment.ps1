param(
    [string]$OutputPath = "",
    [switch]$Force
)

$ErrorActionPreference = "Stop"

$serverRoot = Split-Path -Parent $PSScriptRoot
$repoRoot = Resolve-Path (Join-Path $serverRoot "../..")
$envPath = Join-Path $serverRoot ".env"

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path $repoRoot "docs/idea-environment.local.md"
}

if ((Test-Path $OutputPath) -and -not $Force) {
    throw "$OutputPath already exists. Use -Force to regenerate it."
}

if (-not (Test-Path $envPath)) {
    throw "$envPath does not exist."
}

function Read-DotEnv {
    param([string]$Path)

    $values = @{}
    foreach ($line in Get-Content -Path $Path -Encoding UTF8) {
        $trimmed = $line.Trim()
        if ([string]::IsNullOrWhiteSpace($trimmed) -or $trimmed.StartsWith("#")) {
            continue
        }

        $separatorIndex = $trimmed.IndexOf("=")
        if ($separatorIndex -le 0) {
            continue
        }

        $name = $trimmed.Substring(0, $separatorIndex).Trim()
        $value = $trimmed.Substring($separatorIndex + 1).Trim()
        if (($value.StartsWith('"') -and $value.EndsWith('"')) -or
            ($value.StartsWith("'") -and $value.EndsWith("'"))) {
            $value = $value.Substring(1, $value.Length - 2)
        }
        $values[$name] = $value
    }
    return $values
}

function Require-Value {
    param(
        [hashtable]$Values,
        [string]$Name
    )

    if (-not $Values.ContainsKey($Name) -or [string]::IsNullOrWhiteSpace($Values[$Name])) {
        throw "$envPath is missing required value $Name."
    }
    return $Values[$Name]
}

function Add-EnvBlock {
    param(
        [System.Collections.Generic.List[string]]$Lines,
        [string]$Title,
        [System.Collections.Specialized.OrderedDictionary]$Values
    )

    $Lines.Add("### $Title")
    $Lines.Add("")
    if ($Values.Count -eq 0) {
        $Lines.Add("无需设置环境变量。")
        $Lines.Add("")
        return
    }

    $Lines.Add('```text')
    foreach ($entry in $Values.GetEnumerator()) {
        $Lines.Add("$($entry.Key)=$($entry.Value)")
    }
    $Lines.Add('```')
    $Lines.Add("")
}

$server = Read-DotEnv -Path $envPath

$mysqlAppUser = Require-Value $server "MYSQL_APP_USER"
$mysqlAppPassword = Require-Value $server "MYSQL_APP_PASSWORD"
$authDatabase = Require-Value $server "K12_AUTH_DB_NAME"
$businessDatabase = Require-Value $server "K12_BUSINESS_DB_NAME"
$agentInternalApiKey = Require-Value $server "K12_AGENT_INTERNAL_API_KEY"
$rabbitPassword = Require-Value $server "RABBITMQ_DEFAULT_PASS"
$minioUser = Require-Value $server "MINIO_ROOT_USER"
$minioPassword = Require-Value $server "MINIO_ROOT_PASSWORD"
$minioBucket = Require-Value $server "MINIO_BUCKET"
$minioAvatarBucket = Require-Value $server "MINIO_AVATAR_BUCKET"
$neo4jPassword = Require-Value $server "NEO4J_PASSWORD"
$neo4jDatabase = Require-Value $server "NEO4J_DATABASE"
$redisPassword = Require-Value $server "REDIS_PASSWORD"

$gateway = [ordered]@{}

$iam = [ordered]@{
    K12_AUTH_DB_HOST = "127.0.0.1"
    K12_AUTH_DB_PORT = "3306"
    K12_AUTH_DB_NAME = $authDatabase
    K12_AUTH_DB_USERNAME = $mysqlAppUser
    K12_AUTH_DB_PASSWORD = $mysqlAppPassword
    K12_COURSE_MEDIA_ENABLED = "true"
    K12_MINIO_ACCESS_KEY = $minioUser
    K12_MINIO_BUCKET = $minioAvatarBucket
    K12_MINIO_ENDPOINT = "http://127.0.0.1:9000"
    K12_MINIO_SECRET_KEY = $minioPassword
}

$learning = [ordered]@{
    K12_BUSINESS_DB_HOST = "127.0.0.1"
    K12_BUSINESS_DB_PORT = "3306"
    K12_BUSINESS_DB_NAME = $businessDatabase
    K12_BUSINESS_DB_USERNAME = $mysqlAppUser
    K12_BUSINESS_DB_PASSWORD = $mysqlAppPassword
    K12_AGENT_INTERNAL_API_KEY = $agentInternalApiKey
    K12_COURSE_MEDIA_ENABLED = "true"
    K12_MINIO_ACCESS_KEY = $minioUser
    K12_MINIO_BUCKET = $minioBucket
    K12_MINIO_ENDPOINT = "http://127.0.0.1:9000"
    K12_MINIO_SECRET_KEY = $minioPassword
    K12_NEO4J_DATABASE = $neo4jDatabase
    K12_NEO4J_ENABLED = "true"
    K12_NEO4J_PASSWORD = $neo4jPassword
    K12_NEO4J_SEED_ON_STARTUP = "true"
    K12_NEO4J_URI = "bolt://127.0.0.1:7687"
    K12_NEO4J_USERNAME = "neo4j"
    K12_REDIS_ENABLED = "true"
    K12_REDIS_HOST = "127.0.0.1"
    K12_REDIS_PASSWORD = $redisPassword
    K12_REDIS_PORT = "6379"
}

$agent = [ordered]@{
    K12_BUSINESS_DB_HOST = "127.0.0.1"
    K12_BUSINESS_DB_PORT = "3306"
    K12_BUSINESS_DB_NAME = $businessDatabase
    K12_BUSINESS_DB_USERNAME = $mysqlAppUser
    K12_BUSINESS_DB_PASSWORD = $mysqlAppPassword
    K12_AGENT_RABBITMQ_ENABLED = "true"
    K12_RABBITMQ_PASSWORD = $rabbitPassword
    K12_AGENT_INTERNAL_API_KEY = $agentInternalApiKey
    K12_AGENT_CODE_QUOTA_ENABLED = "true"
}

$assessment = [ordered]@{
    K12_BUSINESS_DB_HOST = "127.0.0.1"
    K12_BUSINESS_DB_PORT = "3306"
    K12_BUSINESS_DB_NAME = $businessDatabase
    K12_BUSINESS_DB_USERNAME = $mysqlAppUser
    K12_BUSINESS_DB_PASSWORD = $mysqlAppPassword
    K12_ASSESSMENT_ATTACHMENTS_ENABLED = "true"
    K12_MINIO_ENDPOINT = "http://127.0.0.1:9000"
    K12_MINIO_ACCESS_KEY = $minioUser
    K12_MINIO_SECRET_KEY = $minioPassword
    K12_MINIO_BUCKET = $minioBucket
}

$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add("# K12 IDEA 本地环境变量")
$lines.Add("")
$lines.Add('本文件把 IDEA 中的线上地址改成当前 Docker 环境，并补上数据库连接密码；不配置 JWT、服务路由或 Nacos。')
$lines.Add("")
$lines.Add("## 使用方式")
$lines.Add("")
$lines.Add("在 IDEA 对应 Spring Boot 运行配置中，用同名代码块替换原有环境变量。")
$lines.Add("Gateway 保持原样；Nacos 不使用。")
$lines.Add("")
$lines.Add("## 运行配置")
$lines.Add("")
Add-EnvBlock -Lines $lines -Title "K12GatewayServiceApplication" -Values $gateway
Add-EnvBlock -Lines $lines -Title "K12IamServiceApplication" -Values $iam
Add-EnvBlock -Lines $lines -Title "K12LearningServiceApplication" -Values $learning
Add-EnvBlock -Lines $lines -Title "K12AgentServiceApplication" -Values $agent
Add-EnvBlock -Lines $lines -Title "K12AssessmentServiceApplication" -Values $assessment

[System.IO.File]::WriteAllLines($OutputPath, $lines, [System.Text.UTF8Encoding]::new($false))

Write-Host "Generated $OutputPath"
Write-Host "Existing IDEA overrides plus required database credentials were regenerated; Gateway has no environment variables."
Write-Host "Secrets were read from deploy/server/.env and were not printed."
