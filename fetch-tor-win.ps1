
if (Test-Path -Path "Tor\") {
    rm -r Tor
}

Invoke-WebRequest -Uri https://git.openprivacy.ca/openprivacy/buildfiles/raw/branch/master/tor/tor-0.4.8.17-windows-x86_64.zip -OutFile tor.zip

if ((Get-FileHash tor.zip -Algorithm sha512).Hash -ne '018984dbf2f38d513fc82e8d3187f9736b5db207b5da9b66f25322041f90216e8ac91668cbf7b9f1f21806288f0314b7995b34d233f31c12cee6fa727a3baab1' ) { Write-Error 'tor.zip sha512sum mismatch' }

Expand-Archive -Path tor.zip -DestinationPath Tor
