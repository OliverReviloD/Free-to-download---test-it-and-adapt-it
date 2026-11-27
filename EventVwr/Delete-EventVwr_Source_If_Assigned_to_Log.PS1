# $Script:EventVwrSourceName     = "BIOSDetection" # "BIOSRemediation"
# $Script:EventVwrLogName        = "Dell"

# ----------------------------------------------------------
function Delete-EventVwr_Source_If_Assigned_to_Log {
    param ( [string]$SourceName = 'Custom_Source_Name', [string]$LogName = 'Application'    )
    
    # Example
    #      $LogName = "Dell"
    #      $Script:EventVwrSourceName =  "BIOSDetection" 
    #      $Result = Delete-EventVwr_Source_If_Assigned_to_Log -SourceName  $Script:EventVwrSourceName         -LogName $LogName 

    <#
        # $DcuEvtLogName =  "DellCommandUpdate"
        # Get-EventLog -List | Where { $_.log -eq $DcuEvtLogName  }
        Get-WmiObject Win32_NTEventlogFile -Filter "logfilename='TestLog'" | foreach {$_.Sources}
        Remove-EventLog -Source 'DCUBlocklist'
        Remove-EventLog -Source 'DCURegValue'
        Remove-EventLog -Source 'DCUBlocklistScriptResult'
        Remove-EventLog -LogName "$DcuEvtLogName"

        # remove-variable DcuEvtLogName 
    #>


    $FctName = "Delete-EventVwr_Source_If_Assigned_to_Log() -"
    Write-Host "$FctName Query if event source '$SourceName' exists"

    if (-not [System.Diagnostics.EventLog]::SourceExists($SourceName)) 
        {
        Write-Host "$FctName Event source '$SourceName' does not exist" 
        return $True 
        }

    Write-Host "$FctName Event source '$SourceName' exists" -Verbose

    [System.Array]$SourcesWhichAreAssignedToLogFile = @()
    $SourcesWhichAreAssignedToLogFile = (Get-WmiObject Win32_NTEventlogFile -Filter "logfilename='$LogName'").Sources
    if ( $SourcesWhichAreAssignedToLogFile -ne $Null )
        {
        ForEach ( $AssignedSource in $SourcesWhichAreAssignedToLogFile )
            {
            if ( $AssignedSource -eq $SourceName ) 
                { 
                Write-Host "$FctName Event source '$SourceName' is assigned to log file '$LogName' - assigment will get removed"

                Remove-EventLog -Source $SourceName -Verbose
                
                Write-Host "$FctName Event source '$SourceName' was assigned to log file '$LogName' - single source is removed "
                Write-Host "$FctName remaining sources = '$( (Get-WmiObject Win32_NTEventlogFile -Filter "logfilename='$LogName'").Sources )'"
                return $True
                }   
            }
        }
    Write-Host "$FctName Event source '$SourceName' is not assigned to log file '$LogName'."
    return $True
    }
