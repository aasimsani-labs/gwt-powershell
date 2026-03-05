function Get-GwtHomePath {
    [CmdletBinding()]
    [OutputType([string])]
    param()

    if ($env:HOME) { return $env:HOME }
    if ($env:USERPROFILE) { return $env:USERPROFILE }
    return [System.Environment]::GetFolderPath('UserProfile')
}
