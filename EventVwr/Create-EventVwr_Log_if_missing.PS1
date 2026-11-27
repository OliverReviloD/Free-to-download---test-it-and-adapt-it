# $Script:EventVwrSourceName     = "BIOSDetection" # "BIOSRemediation"
# $Script:EventVwrLogName        = "Dell"

function Create-EventVwr_Log_if_missing {
    param ( [string]$SourceName = 'Custom_Source_Name', [string]$LogName = 'Dell'    )

    # check if Eventviewer knows a event log 'Dell'
    
    $FctName = "Create-EventVwr_Log_if_missing() -"

    $EventVwrLogs = Get-EventLog -List | Where { $_.log -eq $LogName  }
    if ( $EventVwrLogs -eq $Null ) {
        Write-Host "$FctName no  Event-Viewer logfile '$LogName' exists "

        # The system registers the new source for the new log, but the log is not created until the first entry is written to it.
        # The associated file is stored in the $env:SystemRoot\System32\Config directory on the specified computer.
        # The file name is the first eight characters of the Log property with an .evt file name extension.

        # 
        # Only the first eight characters of a custom log name are significant, 
        # and there is already another log on the system using the first eight characters of the name given. 
        # example-ERROR:  Name given: 'DellLogAnalyticsTest', name of existing log: 'DellLogAnalytics'.
        #
        if ( $LogName.Length -gt 8 )
            {
            $LogName8Char = $LogName.Substring(0,8) 
            $EvtLogObj = Get-EventLog -List | Where { $_.log -like  "$LogName8Char*" }
            if ( $EvtLogObj -ne $Null -and $LogName -ne $($EvtLogObj.log) ) {
            Write-Host "$FctName invaild logfile name on this unit - a similar logfile already exists ( first eight characters identical )"
            Write-Host "$FctName invaild logfile name on this unit - existing log name '$($EvtLogObj.log)'"
            return $false
            }
        }
        Write-Host "$FctName new Event-Viewer logfile '$LogName' will get created   -  New-EventLog -LogName $LogName -Source $SourceName"
        if ( (Query-Elevation_RunAsAdmin) -eq $True )
            {
            New-EventLog -LogName $LogName -Source $SourceName 
            Write-Host "$FctName new Event-Viewer logfile '$LogName' created "
            }
        else
            {
            return $false
            }
        
        # Get-EventLog -LogName "$LogName"
        Write-Host "$FctName Assigned sources (e.g. available filters)  = ...."
        Get-WmiObject win32_nteventlogfile -Filter "logfilename='$LogName'"  | foreach {$_.sources}
        # Write-EventLog -LogName $LogName -Source $SourceName -EntryType Information -EventId 0 -Message "LogFile created by PS1" # -ErrorAction SilentlyContinue
        }
    else 
        {
        # Get-EventLog -LogName "$LogName"
        Write-Host "$FctName Event-Viewer logfile '$LogName' already exists "
        Get-WmiObject win32_nteventlogfile -Filter "logfilename='$LogName'"
        $AssignedSources = Get-WmiObject win32_nteventlogfile -Filter "logfilename='$LogName'" | foreach {$_.sources}
        foreach ( $SourceName in $AssignedSources )  {  Write-Host "$FctName Assigned sources (e.g. available filters)  = '$SourceName'"     }
        }

    $EventVwrLogs = Get-EventLog -List | Where { $_.log -eq $LogName  }
    if ( $EventVwrLogs -eq $Null ) { return $False }
    Return $True
    }
