# SonarQube Extractor - Dependency Validation
# Target: Rust 1.78.0
# Compatible with Windows PowerShell 5.1 and PowerShell 7

$ErrorActionPreference = "Stop"

Write-Host "`n=== 1. Environment ===" -ForegroundColor Cyan

rustc --version
cargo --version

Write-Host "PowerShell: $($PSVersionTable.PSVersion)"

# Create an isolated temporary project
$testDir = Join-Path ([System.IO.Path]::GetTempPath()) `
    ("sonar-dependency-check-" + [guid]::NewGuid().ToString("N"))

New-Item -ItemType Directory -Path $testDir | Out-Null
New-Item -ItemType Directory -Path "$testDir\src" | Out-Null

Write-Host "Test directory: $testDir"

Write-Host "`n=== 2. Registry Connectivity ===" -ForegroundColor Cyan

$endpoints = @(
    "https://index.crates.io/config.json",
    "https://crates.io/api/v1/crates/serde",
    "https://static.crates.io/crates/serde/serde-1.0.203.crate"
)

foreach ($endpoint in $endpoints) {
    try {
        $response = Invoke-WebRequest `
            -Uri $endpoint `
            -Method Get `
            -UseBasicParsing `
            -TimeoutSec 15

        Write-Host "[PASS] $endpoint" -ForegroundColor Green
    }
    catch {
        Write-Host "[FAIL] $endpoint" -ForegroundColor Red
        Write-Host $_.Exception.Message
    }
}

Write-Host "`n=== 3. Individual Crate Checks ===" -ForegroundColor Cyan

$crates = [ordered]@{
    "reqwest"            = "0.11.27"
    "serde"              = "1.0.203"
    "serde_json"         = "1.0.117"
    "clap"               = "4.5.4"
    "thiserror"          = "1.0.61"
    "tracing"            = "0.1.40"
    "tracing-subscriber" = "0.3.18"
    "chrono"             = "0.4.38"
    "sha2"               = "0.10.8"
    "url"                = "2.5.0"
    "tempfile"           = "3.10.1"
    "httpmock"           = "0.7.0"
}

Push-Location $testDir

try {
    foreach ($crate in $crates.Keys) {
        $version = $crates[$crate]

        Write-Host "`nChecking $crate@$version"

        cargo info "$crate@$version"

        if ($LASTEXITCODE -eq 0) {
            Write-Host "[PASS] $crate" -ForegroundColor Green
        }
        else {
            Write-Host "[FAIL] $crate" -ForegroundColor Red
        }
    }

    Write-Host "`n=== 4. Create Test Project ===" -ForegroundColor Cyan

    @'
[package]
name = "sonar-dependency-check"
version = "0.1.0"
edition = "2021"
rust-version = "1.78"

[dependencies]
reqwest = { version = "=0.11.27", default-features = false, features = ["blocking", "json", "native-tls"] }
serde = { version = "=1.0.203", features = ["derive"] }
serde_json = "=1.0.117"
clap = { version = "=4.5.4", features = ["derive"] }
thiserror = "=1.0.61"
tracing = "=0.1.40"
tracing-subscriber = "=0.3.18"
chrono = { version = "=0.4.38", features = ["serde"] }
sha2 = "=0.10.8"
url = "=2.5.0"

[dev-dependencies]
tempfile = "=3.10.1"
httpmock = "=0.7.0"
'@ | Set-Content -Path "Cargo.toml" -Encoding ASCII

    @'
fn main() {
    println!("Sonar dependency validation successful.");
}

#[cfg(test)]
mod tests {
    #[test]
    fn smoke_test() {
        assert_eq!(2 + 2, 4);
    }
}
'@ | Set-Content -Path "src\main.rs" -Encoding ASCII

    Write-Host "`n=== 5. Dependency Resolution ===" -ForegroundColor Cyan

    cargo generate-lockfile

    if ($LASTEXITCODE -ne 0) {
        throw "Dependency resolution failed."
    }

    Write-Host "`n=== 6. Download Dependencies ===" -ForegroundColor Cyan

    cargo fetch --locked

    if ($LASTEXITCODE -ne 0) {
        throw "Dependency download failed."
    }

    Write-Host "`n=== 7. Compiler Compatibility ===" -ForegroundColor Cyan

    cargo check --locked --all-targets

    if ($LASTEXITCODE -ne 0) {
        throw "Compiler compatibility check failed."
    }

    Write-Host "`n=== 8. Build and Link ===" -ForegroundColor Cyan

    cargo build --locked

    if ($LASTEXITCODE -ne 0) {
        throw "Build failed."
    }

    Write-Host "`n=== 9. Test Dependencies ===" -ForegroundColor Cyan

    cargo test --locked

    if ($LASTEXITCODE -ne 0) {
        throw "Test compilation or execution failed."
    }

    Write-Host "`n=== ALL CHECKS PASSED ===" -ForegroundColor Green
}
catch {
    Write-Host "`n=== VALIDATION FAILED ===" -ForegroundColor Red
    Write-Host $_.Exception.Message
}
finally {
    Pop-Location

    Write-Host "`nTest files retained at:"
    Write-Host $testDir
}
