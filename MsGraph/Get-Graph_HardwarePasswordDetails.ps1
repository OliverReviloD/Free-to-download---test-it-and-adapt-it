# 2026-12-18
#       Query Intune stored BIOS password via MS-Graph
#
<#
    Function Return 

    Id                                   serialNumber currentPassword previousPasswords       
    --                                   ------------ --------------- -----------------       
    1df1f77b-bcae-47a2-8429-9c35ee4511f7 16Zxxxx                      q]}x-JmPLM              
    9a82c036-f769-47ac-aa24-3a1afa923169 9JQxxxx                                              
    dc19d56b-7bcb-4229-b16c-f38e60d3e268 9JQxxxx                                              
    b4fc0a2e-09fe-46bd-bec4-bee9b51377a6 C59xxxx                      {H2O/eW^h}[, n=>G;|8%$r}
    a9921727-f34d-4dcb-abf4-390e8b7a24b5 JH3xxxx      UGFtq26O{h      UGFtq26O{h              
    d607ccb4-5d69-440c-a055-8d812709a855 9JQxxxx                      r6b>Y>h;21              
    19c1bcc8-09fb-436f-bfca-da248e78b53a 16Zxxxx      kIQqGBo!zz      kIQqGBo!zz              

        # id = The unique identifier for the managed device. 
        #      This ID is assigned at enrollment time. 
        #      This is different than the Entra device ID, this one is for the managedDevice object itself. 
        #      Supports: $filter, $select, $top, $OrderBy, $skip. 
        #      This property is read-only.


#>
function Get-Graph_HardwarePasswordDetails
    {
    
    [OutputType([PsCustomObject])]
    param ([String]$MgGraph_URL = "https://graph.microsoft.com/beta/deviceManagement/hardwarePasswordDetails"  )
        
    # In this section we will connect to MSGraph and query the serial number of the device and then
    # look it up to see if there is a current password that was set by Dell Command | Endpoint Configure for Microsoft Intune

    # This is the path within MSGraph that contains all of the DCICMI password information
    # --------------------------------
    # $MgGraph_URL             = "https://graph.microsoft.com/beta/deviceManagement/hardwarePasswordDetails"               # https://learn.microsoft.com/en-us/graph/api/intune-deviceconfig-hardwarepassworddetail-get
    # $MgGraph_RequiredScopes  = @("DeviceManagementManagedDevices.PrivilegedOperations.All")                              # MS-Website
    #
    # just in case:  check your current connection ?  matching scopes?    Run  Get-MgContext and verify property 'Scopes'
    #

    Write-host "Query MSGraph - loop - '$MgGraph_URL'"
    $response = Invoke-MgGraphRequest -Method GET -Uri $MgGraph_URL
    <#
        $response.value | FT | out-String | Write-Host 

        Name                           Value                                                                                                                                                                                                                                                              
        ----                           -----                                                                                                                                                                                                                                                              
        id                             1df1f77b-bcae-47a2-8429-9c35ee4511f7                                                                                                                                                                                                                               
        serialNumber                   16Zxxxx                                                                                                                                                                                                                                                            
        currentPassword                                                                                                                                                                                                                                                                                   
        previousPasswords              {q]}x-JmPLM}                                                                                                                                                                                                                                                       
        ...
        id                             9a82c036-f769-47ac-aa24-3a1afa923169                                                                                                                                                                                                                               
        serialNumber                   9JQxxxx                                                                                                                                                                                                                                                            
        currentPassword                                                                                                                                                                                                                                                                                   
        previousPasswords              {}                                 
    #>
    
    # Retrieve the last password in the previousPasswords array
    # $CurrentPassword = $device.previousPasswords[-1]

    $AllHardwarePasswordInfo = @()
    ForEach ( $obj in $response.value )
        {
        $allHardwarePasswordInfo += [PsCustomObject]@{Id = $($obj.Id) ; serialNumber = $($obj.serialNumber) ; currentPassword = $($obj.currentPassword); previousPasswords = $($obj.previousPasswords)}
        } 
    # $AllHardwarePasswordInfo      | sort SerialNumber | FT | out-String | Write-Host 
    return $AllHardwarePasswordInfo | sort SerialNumber
    }
