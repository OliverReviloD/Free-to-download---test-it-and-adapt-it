# BIOS settings by CIM Interface from NameSpace = "root/dcim/sysman/biosattributes"
$Script:BIOSClasses = @(
                    "EnumerationAttribute",
                    "StringAttribute",
                    "IntegerAttribute",
                    "CollectionAttribute"
                    )

# Compliance settings :          # Format: Class, AttributeName, ExpectedValue
$Script:BIOSComplianceSettings = @(
                                @{ Class = "EnumerationAttribute"; AttributeName = "ChasIntrusion";             ExpectedValue = "SilentEnable" },
                                @{ Class = "EnumerationAttribute"; AttributeName = "kbdBacklightTimeoutAc";     ExpectedValue = "15s" },
                                @{ Class = "EnumerationAttribute"; AttributeName = "PowerWarn";                 ExpectedValue = "Disabled" },
                                @{ Class = "EnumerationAttribute"; AttributeName = "AllowBiosDowngrade";        ExpectedValue = "Enabled" }
                                )

<#
    Script result - example

    Main() - results for class 'EnumerationAttribute'


        IsCompliant AttributeName         ExpectedValue CurrentValue DefaultValue PossibleValue          ReadOnly DisplayName                     
        ----------- -------------         ------------- ------------ ------------ -------------          -------- -----------                     
              False ChasIntrusion         SilentEnable  n/a          n/a          n/a                    n/a      n/a                             
              False KbdBacklightTimeoutAc 15s           10s          10s          {5s, 10s, 15s, 30s...}          Keyboard Backlight Timeout on AC
              False PowerWarn             Disabled      Enabled      Enabled      {Disabled, Enabled}             Enable Adapter Warnings         
               True AllowBiosDowngrade    Enabled       Enabled      Enabled      {Disabled, Enabled}             Allow BIOS Downgrade            


    Main() - results for class 'StringAttribute'
    Main() - results for class 'IntegerAttribute'
    Main() - results for class 'CollectionAttribute'

#>

function Get-BIOSSetting_Single  {
    param ([PSCustomObject]$BIOSComplianceSetting )    # Class = "EnumerationAttribute"; AttributeName = "AllowBiosDowngrade";        ExpectedValue = "Enabled"
    <#
    .SYNOPSIS
            This function scans BIOS settings by CIM Interface .
    .DESCRIPTION
            Current BIOS Attribute will get collected and returned as JSON object
    Return   
            JSON object
    #>

    $FctName = "Get-BIOSSettings_Single() -"
    $BIOSData = @{}
    $BiosNameSpace = "root/dcim/sysman/biosattributes"
    try
        {
        $Instances = Get-CimInstance -Namespace $BiosNameSpace -ClassName $BIOSComplianceSetting.Class # -ErrorAction Stop
        # Remove duplicate attributes (keep first occurrence only)
        $UniqueInstances = $Instances | Group-Object -Property AttributeName | ForEach-Object { $_.Group | Select-Object -First 1 }
        # 
        $BIOSData[$BIOSComplianceSetting.Class] = $UniqueInstances  | Where { $_.AttributeName -eq $BIOSComplianceSetting.AttributeName } | Select DisplayName,AttributeName,CurrentValue,DefaultValue,PossibleValue,ReadOnly,ExpectedValue,IsCompliant | ConvertTo-Json # -Depth 3
        }
    catch
        {
        Write-Warning "$FctName Failed to query Namespace '$BiosNameSpace' class '$($BIOSComplianceSetting.Class)'"
        $BIOSData[$BIOSComplianceSetting.Class] = $Null
        return $BIOSData
        }
    
    $ObjTmp = $BIOSData[$BIOSComplianceSetting.Class] | convertfrom-JSon
    if ($ObjTmp) 
        {
        $ObjTmp.ExpectedValue = $BIOSComplianceSetting.ExpectedValue
        if ( $ObjTmp.CurrentValue -eq  $BIOSComplianceSetting.ExpectedValue )  { $ObjTmp.IsCompliant = $True  }
        else                                                                   { $ObjTmp.IsCompliant = $False }
        $BIOSData[$BIOSComplianceSetting.Class] = $ObjTmp | convertTo-Json 
        }
    else
        {
        # if this Attribute does not exist in BIOS
        $BIOSData[$BIOSComplianceSetting.Class] = @{ `
            IsCompliant = $false;                                    `
            AttributeName = $($BIOSComplianceSetting.AttributeName); `
            ExpectedValue = $BIOSComplianceSetting.ExpectedValue;    `
            CurrentValue  = "n/a";                                   `
            DefaultValue  = "n/a";                                   `
            PossibleValue = "n/a";                                   `
            ReadOnly      = "n/a";                                   `
            DisplayName   = "n/a";                                   `
            }                                                           | ConvertTo-Json 
        }
    return $BIOSData
    }

Function Main {
    clear-Host
    $FctName = "Main() -"
    $ComplianceSetting_Current_All_JSON = @()

    # ############################################################################## 
    # ##################### query every BIOS settings ##############################
    # ############################################################################## 
    foreach ($ComplianceSetting in $BIOSComplianceSettings)
        {
        Write-Host "$FctName '$($ComplianceSetting.Class)' - '$($ComplianceSetting.AttributeName)' - '$($ComplianceSetting.ExpectedValue)' - query BIOS"
        $ComplianceSetting_Current_Single_JSON = Get-BIOSSetting_Single -BIOSComplianceSetting $ComplianceSetting
        
        <#
            $ComplianceSetting_Current_JSON  | out-String | write-Host
            => 
                Name                           Value                                                                                                                                                                                                         
                ----                           -----                                                                                                                                                                                                         
                EnumerationAttribute           {...                                                                                                                                                                                                          
        #>

        <#
            Write-Host $ComplianceSetting_Current_Single_JSON.$($ComplianceSetting.Class)   # EnumerationAttribute
            =>
                {
                    "DisplayName":  "Allow BIOS Downgrade",
                    "AttributeName":  "AllowBiosDowngrade",
                    "CurrentValue":  "Enabled",
                    "DefaultValue":  "Enabled",
                    "PossibleValue":  [
                                          "Disabled",
                                          "Enabled"
                                      ],
                    "ReadOnly":  null
                }
        #>
        if (  ( $ComplianceSetting_Current_Single_JSON.$($ComplianceSetting.Class) | ConvertFrom-JSON).CurrentValue -eq 'n/a')
            {
            Write-Host "$FctName '$($ComplianceSetting.Class)' - '$($ComplianceSetting.AttributeName)' - does not exist"
            }
        else
            {
            Write-Host "$FctName '$($ComplianceSetting.Class)' - '$($ComplianceSetting.AttributeName)' - exists"
            }
        $ComplianceSetting_Current_All_JSON += $ComplianceSetting_Current_Single_JSON
        }
        
    # ############################################################################## 
    # ##################### output of results ######################################
    # ############################################################################## 
        
    Write-Host ""
    ForEach($Class in $Script:BIOSClasses)    # "EnumerationAttribute","StringAttribute","IntegerAttribute","CollectionAttribute"
        {
        Write-Host "$FctName results for class '$Class'"
        if ( $ComplianceSetting_Current_All_JSON.$Class )
            {
            $ComplianceSetting_Current_All_JSON.$Class | ConvertFrom-JSON | select IsCompliant,AttributeName,ExpectedValue,CurrentValue,DefaultValue,PossibleValue,ReadOnly,DisplayName  |ft| out-string | write-host
            }
        }

    return $ComplianceSetting_Current_All_JSON
    }
$BiosReturn_CLASS_JSON = Main



