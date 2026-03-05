BeforeAll {
    $modulePath = Join-Path $PSScriptRoot '../../GWT/GWT.psd1'
    Import-Module $modulePath -Force
}

Describe 'Get-GwtHomePath' {
    It 'returns a non-empty path' {
        $result = InModuleScope GWT { Get-GwtHomePath }
        $result | Should -Not -BeNullOrEmpty
    }

    It 'returns $env:HOME when set' {
        $testPath = Join-Path ([System.IO.Path]::GetTempPath()) 'gwt-home-test'
        $origHome = $env:HOME
        try {
            $env:HOME = $testPath
            $result = InModuleScope GWT { Get-GwtHomePath }
            $result | Should -Be $testPath
        }
        finally {
            $env:HOME = $origHome
        }
    }

    It 'falls back when $env:HOME is not set' {
        $origHome = $env:HOME
        try {
            $env:HOME = $null
            $result = InModuleScope GWT { Get-GwtHomePath }
            $result | Should -Not -BeNullOrEmpty
        }
        finally {
            $env:HOME = $origHome
        }
    }
}

Describe 'IsWindows compatibility shim' {
    It 'module-scoped $script:IsWindows is a boolean' {
        $result = InModuleScope GWT { $script:IsWindows }
        $result | Should -BeOfType [bool]
    }

    It 'module-scoped $script:IsWindows is truthy on this platform' {
        # On macOS/Linux PS 7+ this reflects the real value;
        # on Windows PS 5.1 the shim provides $true
        $result = InModuleScope GWT { $script:IsWindows }
        $expected = if ($IsWindows) { $true } else { $false }
        $result | Should -Be $expected
    }
}

Describe 'PS 5.1 compatibility - source code checks' {
    It 'Invoke-GwtPostCreate.ps1 does not hardcode pwsh executable' {
        $content = Get-Content (Join-Path $PSScriptRoot '../../GWT/Private/Invoke-GwtPostCreate.ps1') -Raw
        # Should not have bare 'pwsh' as a command (allow in comments)
        $content | Should -Not -Match '&\s+pwsh\b'
    }

    It 'Set-GwtConfiguration.ps1 does not use multi-arg Join-Path' {
        $content = Get-Content (Join-Path $PSScriptRoot '../../GWT/Public/Set-GwtConfiguration.ps1') -Raw
        # Join-Path with 3+ string arguments (not nested calls)
        $content | Should -Not -Match 'Join-Path\s+\S+\s+''[^'']+''[\s]+''[^'']+'
    }

    It 'Get-GwtConfig.ps1 does not use bare $env:HOME' {
        $content = Get-Content (Join-Path $PSScriptRoot '../../GWT/Private/Get-GwtConfig.ps1') -Raw
        $content | Should -Not -Match '\$env:HOME'
    }
}
