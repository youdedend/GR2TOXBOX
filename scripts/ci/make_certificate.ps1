<#
.SYNOPSIS
    Provides the certificate that signs the Xbox Dev Mode package.

.DESCRIPTION
    Xbox Dev Mode accepts a package signed by a certificate the console trusts.
    For a sideloaded build that certificate is self-signed: the user installs the
    .cer on the console (Xbox Device Portal -> Certificates) and then the .msix.

    The certificate has to be the SAME one on every run. A package signed by a
    different certificate is not an update of the installed one: the console
    refuses it until the old package is uninstalled, and uninstalling wipes
    LocalState -- the game's save data and its caches. A throwaway certificate per
    run therefore cost the user their save data on every build.

    So, in order of preference:

      * GR2_CERT_PFX_BASE64 / GR2_CERT_PASSWORD secrets are set -> use them. This
        is how a fork keeps its own key, or moves to a private one.
      * otherwise -> the certificate committed at xbox/dev-signing.pfx, whose
        password is `devmode`.

    There is no third path. A missing or unreadable certificate fails the job:
    generating a fresh one here would produce a package the console cannot
    install over the previous build.

    The committed key is a Dev Mode sideloading key and nothing else. It is public
    by design -- its .cer ships in every release so the console can trust it --
    and it must never be used for a Store submission. Set the secrets to sign
    with a key that is not in the repository.

    The certificate's subject MUST match the manifest's Identity Publisher
    exactly, which is why the default is the manifest's own
    "CN=GR2toXBOX Dev Mode".
#>
# SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
# SPDX-License-Identifier: GPL-2.0-or-later
param(
    [string]$Subject = "CN=GR2toXBOX Dev Mode",
    [string]$OutDir = "xbox-package/signing",
    [string]$CerName = "GR2port-XboxDevMode.cer",
    [string]$PfxName = "GR2port-XboxDevMode.pfx",
    [string]$CommittedPfx = "xbox/dev-signing.pfx",
    [string]$CommittedPfxPassword = "devmode"
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$cerPath = Join-Path $OutDir $CerName
$pfxPath = Join-Path $OutDir $PfxName

if ($env:GR2_CERT_PFX_BASE64 -and $env:GR2_CERT_PASSWORD) {
    Write-Host "Using the certificate from repository secrets."
    [IO.File]::WriteAllBytes($pfxPath, [Convert]::FromBase64String($env:GR2_CERT_PFX_BASE64))
    $password = $env:GR2_CERT_PASSWORD
} elseif ($env:GR2_CERT_PFX_BASE64 -or $env:GR2_CERT_PASSWORD) {
    throw ("GR2_CERT_PFX_BASE64 and GR2_CERT_PASSWORD must be set together; only one " +
           "of them is configured, so there is no usable certificate.")
} else {
    if (-not (Test-Path $CommittedPfx)) {
        throw ("No signing certificate: the secrets are not configured and the committed " +
               "$CommittedPfx is missing. This job does not generate one -- a package " +
               "signed with a new certificate cannot be installed over the previous build.")
    }
    Write-Host "Using the committed Dev Mode certificate $CommittedPfx."
    Copy-Item $CommittedPfx $pfxPath -Force
    $password = $CommittedPfxPassword
}

# X509Certificate2 with the password, and the same EphemeralKeySet the packaging
# script uses, so no key container is left behind on the runner. The
# Get-PfxCertificate call that used to sit here was both dead (overwritten on the
# next line) and a hang: a protected .pfx makes it prompt on stdin, which nothing
# answers in CI.
$cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
    (Resolve-Path $pfxPath).Path, $password, 'EphemeralKeySet')
try {
    if (-not $cert.HasPrivateKey) {
        throw "The signing certificate at $pfxPath has no private key."
    }
    if ($cert.Subject -ne $Subject) {
        throw ("The signing certificate's subject is '$($cert.Subject)', which is not the " +
               "manifest Publisher '$Subject'. signtool would sign the package and the " +
               "console would then refuse to install it.")
    }

    # Extended Key Usage: code signing (1.3.6.1.5.5.7.3.3). Without it the
    # signature is not an Authenticode signature and the package does not deploy.
    $eku = $cert.Extensions | Where-Object { $_.Oid.Value -eq "2.5.29.37" }
    $ekuOids = @()
    if ($eku) {
        $ekuOids = @($eku.EnhancedKeyUsages | ForEach-Object { $_.Value })
    }
    if ($ekuOids -notcontains "1.3.6.1.5.5.7.3.3") {
        throw ("The signing certificate does not have the Code Signing extended key usage " +
               "(1.3.6.1.5.5.7.3.3); it has: $($ekuOids -join ', ').")
    }

    # A certificate that is outside its validity window signs nothing useful: the
    # console rejects the package with a message about the certificate rather than
    # about the signature.
    $now = Get-Date
    if ($cert.NotBefore -gt $now -or $cert.NotAfter -lt $now) {
        throw ("The signing certificate is outside its validity window " +
               "($($cert.NotBefore.ToString('u')) .. $($cert.NotAfter.ToString('u'))).")
    }

    $cerBytes = $cert.Export(
        [System.Security.Cryptography.X509Certificates.X509ContentType]::Cert)
    [IO.File]::WriteAllBytes($cerPath, $cerBytes)
    $thumbprint = $cert.Thumbprint
    $notAfter = $cert.NotAfter.ToString('u')
} finally {
    $cert.Dispose()
}

# The .cer is what the console trusts; it has to be the public half of the very
# certificate that signed the package, or the install fails with 0x800B0109.
$cerCert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
    (Resolve-Path $cerPath).Path)
try {
    if ($cerCert.Thumbprint -ne $thumbprint) {
        throw "The exported .cer does not match the signing certificate."
    }
} finally {
    $cerCert.Dispose()
}

Write-Host "Certificate thumbprint: $thumbprint (valid until $notAfter)"
# The signing step needs the password in the same job only.
"GR2_PFX_PASSWORD=$password" | Out-File -FilePath $env:GITHUB_ENV -Append -Encoding utf8
"GR2_CERT_THUMBPRINT=$thumbprint" | Out-File -FilePath $env:GITHUB_ENV -Append -Encoding utf8
"GR2_CERT_SUBJECT=$Subject" | Out-File -FilePath $env:GITHUB_ENV -Append -Encoding utf8

# The manifest's Publisher must match the certificate subject; fail loudly here
# rather than at signtool time with a cryptic 0x8007000B.
$manifest = Get-Content "uwp/Package.appxmanifest" -Raw
if ($manifest -notmatch [regex]::Escape($Subject)) {
    Write-Error "The package manifest's Publisher does not match '$Subject'."
}
Write-Host "Certificate ready and matched to the manifest Publisher."
