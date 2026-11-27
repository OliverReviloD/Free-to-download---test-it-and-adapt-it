# $Script:EventVwrSourceName     = "BIOSDetection" # "BIOSRemediation"
# $Script:EventVwrLogName        = "Dell"

# ----------------------------------------------------------
function Create-EventVwr_Source_if_missing {
    param ( [string]$SourceName = 'Custom_Source_Name', [string]$LogName = 'Application'    )
    
    # Example
        # $Result = Create-EventVwr_Source_if_missing -SourceName  "BIOSRemediation"         -LogName "Dell"
 
    $FctName = "Create-EventVwr_Source_if_missing() -"
    Write-Host "$FctName Query if event source '$SourceName' exists"
 #   if (-not [System.Diagnostics.EventLog]::SourceExists("Hallo")) { return $False }
    
    if (-not [System.Diagnostics.EventLog]::SourceExists($SourceName)) {
        [System.Diagnostics.EventLog]::CreateEventSource($SourceName, $LogName)
        Write-Host "$FctName Event source '$SourceName' created for log file '$LogName'."
        }
    else
        {
        Write-Host "$FctName Event source '$SourceName' already exist."
        }
    if (-not [System.Diagnostics.EventLog]::SourceExists($SourceName)) { return $False }
    return $True
    }
 
