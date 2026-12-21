<#
    https://learn.microsoft.com/en-us/graph/api/resources/intune-deviceconfig-deviceconfiguration?view=graph-rest-1.0

    GET https://graph.microsoft.com/v1.0/deviceManagement/deviceConfigurations                           #   |select -ExpandProperty Value |select displayName     
    GET https://graph.microsoft.com/v1.0/deviceManagement/deviceConfigurations/{id}?$expand=assignments
    GET https://graph.microsoft.com/v1.0/deviceManagement/deviceConfigurations/{id}/assignments 
    GET https://graph.microsoft.com/v1.0/deviceManagement/deviceConfigurations/{id}/deviceRunStates 
    GET https://graph.microsoft.com/v1.0/deviceManagement/deviceConfigurations/{id}/runSummary

    DeviceManagementConfiguration.Read.All, DeviceManagementConfiguration.ReadWrite.All

#>

<#
        if config "deviceManagement/hardwareConfigurations ID" is given
        
        Query MSGraph - Id -eq '1f5f3328-f3bc-4983-818d-916000b63397' - 'https://graph.microsoft.com/beta/deviceManagement/hardwareConfigurations/{1f5f3328-f3bc-4983-818d-916000b63397}?$expand=assignments'

                @odata.context              : https://graph.microsoft.com/beta/$metadata#deviceManagement/hardwareConfigurations(assignments())/$entity
                id                          : 1f5f3328-f3bc-4983-818d-916000b63397
                version                     : 4
                displayName                 : cctk - WlanAutoSense-Disabled
                description                 : 
                createdDateTime             : 10.01.2025 14:16:36
                lastModifiedDateTime        : 11.11.2025 13:28:29
                fileName                    : WlanAutoSense-Disabled.cctk
                configurationFileContent    : W2NjdGtdDQpXYWxuQXV0b1NlbnNlPURpc2FibGVkDQo=
                hardwareConfigurationFormat : dell
                roleScopeTagIds             : {0}
                perDevicePasswordDisabled   : True
                assignments@odata.context   : https://graph.microsoft.com/beta/$metadata#deviceManagement/hardwareConfigurations('1f5f3328-f3bc-4983-818d-916000b63397')/assignments
                assignments                 : {@{id=1f5f3328-f3bc-4983-818d-916000b63397:3659b1f7-28c6-4186-8644-58e253f80e3a; target=}, @{id=1f5f3328-f3bc-4983-818d-916000b63397:e3c876de-055b-4c75-89f9-8a0b9cd0b1db; target=}, @{id=1f5f3328-f3bc-4983-818d-916000b63397:a833332b-8a70-4837-a849-d331c83f6e01; target=}}

        Decoding CCTK- / INI-file
        
                [cctk]
                WalnAutoSense=Disabled

        Query MSGraph - DisplayName -eq 'cctk - WlanAutoSense-Disabled' - deviceRunStates - 'https://graph.microsoft.com/beta/deviceManagement/hardwareConfigurations/1f5f3328-f3bc-4983-818d-916000b63397/deviceRunStates'
        
                deviceName lastStateUpdateDateTime configurationState configurationOutput configurationError           upn                            userId                              
                ---------- ----------------------- ------------------ ------------------- ------------------           ---                            ------                              
                LAT5420-MK 13.05.2026 08:44:12     fail                                   OEM agent was not installed. JaneDoe@8rmvqq.onmicrosoft.com 443f8b2c-6211-4989-9ba7-aec336af60dc
                P5480      17.12.2026 08:23:42     fail                                   OEM agent was not installed. System account                 00000000-0000-0000-0000-000000000000

        Query MSGraph - DisplayName -eq 'cctk - WlanAutoSense-Disabled' - summary - 'https://graph.microsoft.com/beta/deviceManagement/hardwareConfigurations/1f5f3328-f3bc-4983-818d-916000b63397/runSummary'

                lastRunDateTime     successfulUserCount failedUserCount pendingUserCount errorUserCount notApplicableUserCount unknownUserCount
                ---------------     ------------------- --------------- ---------------- -------------- ---------------------- ----------------
                17.12.2026 08:23:42                   1               3                0              0                      0                0

                lastRunDateTime     successfulDeviceCount failedDeviceCount pendingDeviceCount errorDeviceCount notApplicableDeviceCount unknownDeviceCount
                ---------------     --------------------- ----------------- ------------------ ---------------- ------------------------ ------------------
                17.12.2026 08:23:42                     1                 2                  0                0                        0                  0


        Query MSGraph - query all existing INTUNE groups - 'https://graph.microsoft.com/v1.0/groups'

        Query MSGraph - query HwConf-ID='1f5f3328-f3bc-4983-818d-916000b63397' - assignments -  Groups

        ===============================================
        Query MSGraph - Group 'HW-All DELL Latitude 5420' - 'https://graph.microsoft.com/v1.0/groups/{3659b1f7-28c6-4186-8644-58e253f80e3a}/members'
                .... device 'LAT5420-MK' will get added to '$ArrAssignedDevices'

        ===============================================
        Query MSGraph - Group 'HW-All DELL Precision 5480' - 'https://graph.microsoft.com/v1.0/groups/{e3c876de-055b-4c75-89f9-8a0b9cd0b1db}/members'
                .... device 'P5480' will get added to '$ArrAssignedDevices'

        ===============================================
        Query MSGraph - Group 'HW-All DELL Precision 5560' - 'https://graph.microsoft.com/v1.0/groups/{a833332b-8a70-4837-a849-d331c83f6e01}/members'
                .... group is empty ...

        List of all assigned devices

                id                                   deviceId                             displayName manufacturer model         
                --                                   --------                             ----------- ------------ -----         
                18d0229e-4563-4693-95d6-b4977eecdbc7 9d81b6a5-db1a-4a29-9386-86a6d32cae4d LAT5420-MK  Dell Inc.    Latitude 5420 
                d8183e6e-b9ba-46d8-8e49-2edd9f072ef3 b7969a89-3b0d-42f4-a8d9-873dcb6d9c18 P5480       Dell Inc.    Precision 5480

#>



function Get-Graph_HardwareConfigurations_BiosSettings 
    {
    [OutputType([PsCustomObject])]
    param ([Parameter(Position=0,mandatory=$false)][String]$HardwareConfigurationID)

   # clear-Host
    Set-StrictMode -Version Latest
    $FctName = "Get-Graph_HardwareConfigurations_BiosSettings () -"

    $UriRoot                 = "https://graph.microsoft.com/beta/deviceManagement/hardwareConfigurations" 
    $MgGraph_RequiredScopes  = @("DeviceManagementConfiguration.Read.All")

    $MgContext = Get-MgContext -ErrorAction Stop
    if ( -not $MgContext  ) { return $Null }
    if ($MgGraph_RequiredScopes | Where-Object { $_ -notin $MgContext.Scopes })    
        { Write-Host "$FctName Missing required GRAPH / Intune permissions." -ForegroundColor red ; Return $Null }

    if ( $HardwareConfigurationID -eq $Null -or $HardwareConfigurationID -eq "" )
        {
        $Uri = $UriRoot
        Write-host "`r`n$FctName Query MSGraph - 'Hardware Configurations' - ALL - '$Uri'"
        $configs = Invoke-MgGraphRequest -Method GET -Uri $Uri  -OutputType PSObject
        # $configs.value # | Select-Object id, displayName, '@odata.type'

        <#
            Write-host "`r`n$FctName Filter result by  - hardwareConfiguration- DisplayName"
            $DisplayName = 'cctk - WlanAutoSense-Disabled'
            $HardwareConfigurationID = ($configs.value | Where { $_.DisplayName -eq $DisplayName } ).Id
        #>

        <#
            Platform          Windows 10 and later
            PolicyType        BIOS configurations and other settings


            Intune-GUI: displayName 'cctk - WlanAutoSense-Disabled'

            id                          : 1f5f3328-f3bc-4983-818d-916000b63397
            version                     : 4
            displayName                 : cctk - WlanAutoSense-Disabled
            description                 : 
            createdDateTime             : 10.01.2025 14:16:36
            lastModifiedDateTime        : 11.11.2025 13:28:29
            fileName                    : WlanAutoSense-Disabled.cctk
            configurationFileContent    : 
            hardwareConfigurationFormat : dell
            roleScopeTagIds             : {0}
            perDevicePasswordDisabled   : True

        #>
        return $configs.value
        }
    else
        {
        $Uri = $UriRoot + "/{$HardwareConfigurationID}?`$expand=assignments"
        Write-host "`r`n$FctName Query MSGraph - Id -eq '$HardwareConfigurationID' - '$Uri'"
        $configs = Invoke-MgGraphRequest -Method GET -Uri $Uri  -OutputType PSObject
        $configs # | Select-Object id, displayName, hardwareConfigurationFormat, perDevicePasswordDisabled, fileName, 
        $AssignementsAll = $configs.assignments
        $DisplayName     = $configs.DisplayName

        Write-host "$FctName Decoding CCTK- / INI-file"
        if ($configs.configurationFileContent) 
            {   # Base64-coded string
            $bytes = [System.Convert]::FromBase64String($configs.configurationFileContent)
            $decodedText = [System.Text.Encoding]::UTF8.GetString($bytes)
        
            Write-Host $decodedText    -ForegroundColor Cyan
                # Optional 'save as file' :
                # [System.IO.File]::WriteAllBytes("C:\Temp\$($config.fileName)", $bytes)
            }

        $Uri = $UriRoot + "/$HardwareConfigurationID/deviceRunStates"
        Write-host "`r`n$FctName Query MSGraph - DisplayName -eq '$DisplayName' - deviceRunStates - '$Uri'"
        $configs = Invoke-MgGraphRequest -Method GET -Uri $Uri  -OutputType PSObject
        $configs.value  | Select-Object deviceName, lastStateUpdateDateTime,  configurationState,configurationOutput , configurationError, UPN, UserId | FT

        $Uri = $UriRoot + "/$HardwareConfigurationID/runSummary"
        Write-host "`r`n$FctName Query MSGraph - DisplayName -eq '$DisplayName' - summary - '$Uri'"
        $configs = Invoke-MgGraphRequest -Method GET -Uri $Uri  -OutputType PSObject
        $configs  | Select-Object lastRunDateTime, successfulUserCount,  failedUserCount ,   pendingUserCount,   errorUserCount,   notApplicableUserCount,  unknownUserCount   | FT
        $configs  | Select-Object lastRunDateTime, successfulDeviceCount,failedDeviceCount , pendingDeviceCount, errorDeviceCount, notApplicableDeviceCount,unknownDeviceCount | FT

        ###################################
        # is group (ID) still available - maybe deleted in the meantimne ?
        # sometimes Intune still stores an invalid ( deleted) GroupId for an assignment
        # this query prevents an later on Try-Catch loop
        $ExistingGroups_Url = "https://graph.microsoft.com/v1.0/groups" 
        Write-host "$FctName Query MSGraph - query all existing INTUNE groups - '$ExistingGroups_Url'"
        $ExistingGroups = Invoke-MgGraphRequest -Method GET -Uri $ExistingGroups_Url -OutputType PSObject

        Write-host "`r`n$FctName Query MSGraph - query HwConf-ID='$HardwareConfigurationID' - assignments -  Groups"
        $ArrAssignedDevices = @()
        ForEach( $a in $AssignementsAll )
            {
            Write-Host "$FctName ==============================================="
            $response_TargetGroup = $ExistingGroups.value | where { $_.id -eq $a.target.groupId }
            if ( $response_TargetGroup -eq $Null )
                {
                Write-host 
                Write-host "$FctName ... - genereal existence of group '$($a.target.groupId)' -  DOES NOT EXIST -> Continue with next 'ForEach'" -ForegroundColor Red
                Write-host 
                Continue
                }
            else
                {
                $Uri_TargetGroupMembers = "https://graph.microsoft.com/v1.0/groups/{$($a.target.groupId)}/members"
                Write-host "$FctName Query MSGraph - Group '$($response_TargetGroup.displayName)' - '$Uri_TargetGroupMembers'"
                $response_TargetGroupMembers = Invoke-MgGraphRequest -Method GET -Uri $Uri_TargetGroupMembers -OutputType PSObject
                if ( $response_TargetGroupMembers.value   ) 
                    {
                    forEach( $Dev in  $response_TargetGroupMembers.value )
                        {
                        if ( $ArrAssignedDevices | Where { $_.id -eq $Dev.id } )
                            {
                            Write-Host "$FctName .... device '$($Dev.displayName)' is already added to `'`$ArrAssignedDevices'" -ForegroundColor Yellow
                            }
                        else
                            {
                            Write-Host "$FctName .... device '$($Dev.displayName)' will get added to `'`$ArrAssignedDevices'"  -ForegroundColor cyan
                            $ArrAssignedDevices += $Dev
                            }
                        }
                    }
                else
                    {
                    Write-Host "$FctName .... group is empty ..."
                    }
                Write-Host
                }
            }
        Write-Host "`r`n$FctName List of all assigned devices"
        $ArrAssignedDevices    | select id,deviceId,displayName, manufacturer,model  | ft
        return $ArrAssignedDevices
        }
    }

cls
Get-Graph_HardwareConfigurations_BiosSettings -HardwareConfigurationID '1f5f3328-f3bc-4983-818d-916000b63397'
