# 2026-12-18

<#
.NOTES
     https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_comment_based_help?view=powershell-7.6#comment-based-help-keywords

.Example 
    $MgGraph_RequiredScopes  = @("User.Read.All","Group.Read.All")
    if ( $False -eq (Confirm_MsGraph_MgContext_Required_Scopes -requiredScopes $MgGraph_RequiredScopes )   )   { return 9009 }   

.Example

    $MgGraph_URL             = "https://graph.microsoft.com/beta/deviceManagement/hardwarePasswordInfo"                 
    $MgGraph_RequiredScopes  = @("DeviceManagementConfiguration.Read.All","DeviceManagementConfiguration.ReadWrite.All")

    if ( $True -eq (Confirm_MsGraph_MgContext_Required_Scopes -RequiredScopes $MgGraph_RequiredScopes)   )   
        {
        # .....   do something ....
        }
    else
        { 
        Write-Host "$FctName Rerquired GRAPH scopes are not fullfilled, cannot query desired GRAPH Url"
        Write-Host "$FctName MgGraph_URL             '$MgGraph_URL'"
        Write-Host "$FctName MgGraph_RequiredScopes  '$MgGraph_RequiredScopes'"
        # return 9009 
        }   

.OutPuts   
    "Write-Host"

        Confirm_MsGraph_MgContext_Required_Scopes() - PS-module 'Microsoft.Graph.Authentication' is loaded - continue
        Confirm_MsGraph_MgContext_Required_Scopes() - Get-MgContext     - NO active connection detected
    
    or
   
        Confirm_MsGraph_MgContext_Required_Scopes() - PS-module 'Microsoft.Graph.Authentication' is loaded - continue
        Confirm_MsGraph_MgContext_Required_Scopes() - Connected with granted scopes: 

            Device.Read.All
            DeviceManagementApps.Read.All
            ...
            DeviceManagementScripts.Read.All
            Group.Read.All
            User.Read.All

        Confirm_MsGraph_MgContext_Required_Scopes() - All required permissions are present. Proceeding...

    or
        Confirm_MsGraph_MgContext_Required_Scopes() - Connected with granted scopes: 

        no Scopes / Permissions granted

        Confirm_MsGraph_MgContext_Required_Scopes() - Missing required scopes:       'User.Read.All'
        Confirm_MsGraph_MgContext_Required_Scopes() - -- Please run:                               Connect-MgGraph -Scopes 'User.Read.All'
        Confirm_MsGraph_MgContext_Required_Scopes() - -- or use a different Entra application for 'Connect-MgGraph' with matching scopes / permissions
        Confirm_MsGraph_MgContext_Required_Scopes() - Missing required permissions.


    "Return"

        $True or $False
#>


Function Confirm_MsGraph_MgContext_Required_Scopes  {
    [OutputType([bool])]
    param ([Array]$requiredScopes = @("User.Read.All","Group.Read.All")  )

    Set-StrictMode -Version Latest
    $FctName = "Confirm_MsGraph_MgContext_Required_Scopes() -"

    # ------------------------------------------------------------------------
    #   check if MsGraph module is loaded, else 'Get-MgContext' is unknown
    $Required_PSM_ModuleName ="Microsoft.Graph.Authentication"
    if ( $Null -eq (Get-Module -Name $Required_PSM_ModuleName) ) { 
        Write-Host "$FctName PS-module '$Required_PSM_ModuleName' is not loaded - return `$false"
        Return $False 
        }
    else
        {
        # Write-Host "$FctName PS-module '$Required_PSM_ModuleName' is loaded - continue"
        }
    # ------------------------------------------------------------------------
    # query current connection context
    $MgContext  = $Null
    try
        {
       # Write-Host "$FctName query value of 'Get-MgContext'"
        $MgContext = Get-MgContext # -ErrorAction SilentlyContinue | Out-Null
       # Write-Host "$FctName 'Get-MgContext' succeeded"
        }
    catch 
        {
        # Write-Host "$FctName 'Get-MgContext'   - failed" -ForegroundColor Red
        Write-Host "$FctName - NO active connection detected" -ForegroundColor red 
        Return $False 
        }
    
    if ( $MgContext ) 
        { 
        $grantedScopes  = $MgContext | Select -ExpandProperty Scopes | Sort 
        
        # Write-Host "$FctName Connected with granted scopes: '$($grantedScopes -join ',')'"
        Write-Host "$FctName Connected with granted scopes: `r`n"
        if ( $grantedScopes )  { Write-Host ( $grantedScopes | Out-String ) }
        else                   { Write-Host "$FctName no Scopes / Permissions granted`r`n" -ForegroundColor red}

        # $requiredScopes = @("User.Read.All","Group.Read.All")
        # $requiredScopes = @("DeviceManagementConfiguration.Read.All, DeviceManagementConfiguration.ReadWrite.All")   

         # ForEach ( $Scope in $requiredScopes )
         #   {
         #   Write-Host "$FctName Search if required scope '$Scope' is already granted"
         #   }

        if ($MgContext -and ($requiredScopes | Where-Object { $_ -notin $MgContext.Scopes })) 
            {
            
            $missing  = $requiredScopes | Where-Object { $_ -notin $grantedScopes }
            if ($missing) 
                {
                 Write-Host "$FctName Missing required scopes:       '$($missing -join ', ')'" -ForegroundColor red 
                 Write-Host "$FctName -- Please run:                               Connect-MgGraph -Scopes '$($requiredScopes -join "','")'"
                 Write-Host "$FctName -- or use a different Entra application for 'Connect-MgGraph' with matching scopes / permissions"
                }
            Write-Host "$FctName Missing required permissions." -ForegroundColor red 
            Return $False 
            } 
        else 
            {
            Write-Host "$FctName All required permissions are present. Proceeding..." -ForegroundColor green
            Return $True 
            }
        }
    else
        { 
        Write-Host "$FctName Get-MgContext     - NO active connection detected" -ForegroundColor red 
        Return $False 
        }
    }
