Describe "ImportBase64Module" {
    BeforeAll {
        # Should -Invoke is the Should command, so the old "Assert-MockCalled:ModuleName" key has
        # no equivalent that applies only to the mock assertions. The two Should -Invoke calls
        # below pass -ModuleName instead, which keeps the module scope at the call site.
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
