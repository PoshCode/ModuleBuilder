Describe "ImportBase64Module" {
    BeforeAll {
        # Should -Invoke is the Should command, so a "Should:ModuleName" default would apply to
        # every Should call in this file. The two Should -Invoke calls below pass -ModuleName instead.
        $PSDefaultParameterValues = @{
            "Mock:ModuleName" = "ModuleBuilder"
        }

        $Source = Convert-Path (Join-Path $PSScriptRoot ../Integration/Source1/Public/Set-Source.ps1)

        $CommandUnderTest, $Base64 = InModuleScope ModuleBuilder {
            Get-Command ImportBase64Module
            CompressToBase64 (Join-Path $PSScriptRoot ../Integration/Source1/Public/Set-Source.ps1) -Debug
        }

        $Plain = Get-Content $Source -Raw

    }

    It "Calls New-Module with the decompressed script" {
        Mock New-Module
        & $CommandUnderTest $Base64

        Should -Invoke New-Module -ModuleName ModuleBuilder -ParameterFilter {
            "$ScriptBlock" -eq $Plain
        }
    }

    It "Calls Import-Module with the new module" {
        Mock Import-Module
        & $CommandUnderTest $Base64
        Should -Invoke Import-Module -ModuleName ModuleBuilder -ParameterFilter {
            $ModuleInfo[0].Definition -eq $Plain
        }
    }

    # TODO: Test assemblies
}
