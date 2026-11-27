# ----------------------------------------------------------
Function Invoke-TransScript { 
    param ( [string]$TransScriptLogFilePath = $null     )

    # example:
    #         Invoke-TransScript -TransScriptLogFilePath "C:\DELL\Transcript.log"
    #

    #  prepare transscript
    if ( Test-Path $TransScriptLogFilePath  ) { 
        #
        # if transscript is still active, then remove logfile will fail
        #
        remove-item -path  $TransScriptLogFilePath -ErrorAction SilentlyContinue
        }

    if ( Test-Path $TransScriptLogFilePath  ) { 
        Stop-TransScript
        remove-item -path  $TransScriptLogFilePath
        }
    Start-Transcript -Path $TransScriptLogFilePath  -Append | out-null
    }

###############################
Function Example_Main_ScriptFunction
    {
    Invoke-TransScript -TransScriptLogFilePath $Script:TransScriptLogFile
     
    # .... run your code

    Stop-Transcript | out-null
    }
