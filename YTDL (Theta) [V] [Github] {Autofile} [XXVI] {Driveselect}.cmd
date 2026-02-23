@echo off
title %~nx0

:::===NOTES===
:::%~nx0 = filename.ext
:::%~n0 = filename
:::%~f0 = D:\path\filename.ext
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"

:Update
echo %ESC%[33m-----------------------------------------------------%ESC%[0m
echo %ESC%[33mUpdating yt-dlp.exe...%ESC%[0m
echo %ESC%[33m-----------------------------------------------------%ESC%[0m%ESC%[93m
"%~dp0yt-dlp.exe" -U
echo -----------------------------------------------------%ESC%[0m%ESC%[92m
echo Update complete!%ESC%[0m
cls

:DetectBrowser
echo %ESC%[33m-----------------------------------------------------
echo %ESC%[33mDetecting default browser...%ESC%[0m
for /f "tokens=3" %%a in ('reg query "HKCU\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\http\UserChoice" /v ProgId ^| find /i "ProgId"') do set "BrowserProgId=%%a"

set "DefaultBrowser="
echo %BrowserProgId% | find /i "Chrome" >nul && set "DefaultBrowser=chrome"
echo %BrowserProgId% | find /i "Firefox" >nul && set "DefaultBrowser=firefox"
echo %BrowserProgId% | find /i "Edge" >nul && set "DefaultBrowser=edge"
echo %BrowserProgId% | find /i "Brave" >nul && set "DefaultBrowser=brave"
echo %BrowserProgId% | find /i "Opera" >nul && set "DefaultBrowser=opera"
echo %BrowserProgId% | find /i "Vivaldi" >nul && set "DefaultBrowser=vivaldi"

if "%DefaultBrowser%"=="" (
    echo Could not map default browser. Falling back to chrome.
    set "DefaultBrowser=chrome"
) else (
    echo System default browser mapped to: %DefaultBrowser%
)
cls

:Driveselect
echo.                                                                                                                        
echo mmm    mmm mmmmmmmm  mmmmm     mm                      mm    mmmmmmmm  mm                                       mm      
echo  ##m  m##  """##"""  ##"""##   ##                     ##     """##"""  ##                    ##                  ##     
echo   ##mm##      ##     ##    ##  ##                    m#"        ##     ##m####m   m####m   #######    m#####m    "#m    
echo    "##"       ##     ##    ##  ##                    ##         ##     ##"   ##  ##mmmm##    ##       " mmm##     ##    
echo     ##        ##     ##    ##  ##                    ##         ##     ##    ##  ##""""""    ##      m##"""##     ##    
echo     ##        ##     ##mmm##   ##mmmmmm              "#m        ##     ##    ##  "##mmmm#    ##mmm   ##mmm###    m#"    
echo     ""        ""     """""     """"""""               ##        ""     ""    ""    """""      """"    """" ""    ##     
echo                                                        ""                                                       ""      
echo.
echo -----------------------------------------------------
echo Please enter drive letter (C, D, E etc)             ^|
echo -----------------------------------------------------
set /p "drive=%ESC%[94mDrive=%ESC%[0m  :\%ESC%[3D"
goto YTDL.cmd
cls


:YTDL.cmd
cls
title %~n0 =[%drive%:\]= =[%URL%]= =[%Quality%]=.cmd
echo -----------------------------------------------------
echo Please enter video URL (e.g. %ESC%[4;94mhttps://youtu.be/dQw4w9WgXcQ%ESC%[0m)
echo -----------------------------------------------------
set /p URL=%ESC%[4;94mURL%ESC%[0m: %ESC%[4;94m
echo %ESC%[0m-----------------------------------------------------
:::Autocleave list? from URL
set "URL=%URL:"=%"
set "URL=%URL:?list=&%"
set "URL=%URL:?si=&%"
for /f "tokens=1 delims=&" %%a in ("%URL%") do set "URL=%%a"
"%~dp0yt-dlp.exe" --ignore-errors -S "lang:orig" --cookies-from-browser %DefaultBrowser% -F "%URL%"
goto Download

:::MP4s are slightly better than webm:::
:::MKVs are better than MP4s (more open source):::
:Download
title %~n0 =[%drive%:\]= =[%URL%]= =[%Quality%]=.cmd
echo -----------------------------------------------------
echo Please enter desired video quality + audio quality from list above (recommended %ESC%[32m140%ESC%[0m and %ESC%[32m137+140%ESC%[0m)
echo Or press %ESC%[32mEnter%ESC%[0m twice to download the best available formats (%ESC%[32mbestaudio%ESC%[0m) and (%ESC%[32mbestvideo+bestaudio%ESC%[0m)
echo -----------------------------------------------------
:: Pre-set to sentinel so pressing Enter leaves them detectable
set "Quality=_EMPTY_"
set "QualityII=_EMPTY_"
set /p "Quality=%ESC%[41m-f%ESC%[0m "
set /p "QualityII=%ESC%[41m-f%ESC%[0m "
:: If both are empty (user pressed Enter twice), go to defaults
if "%Quality%"=="_EMPTY_" if "%QualityII%"=="_EMPTY_" goto QIII
:: If only QualityII is empty, download just Quality
if "%QualityII%"=="_EMPTY_" goto QI_ONLY
:: Otherwise download both
goto QI

:QI_ONLY
title %~n0 =[%drive%:\]= =[%URL%]= =[%Quality%]=.cmd
echo -----------------------------------------------------
"%~dp0yt-dlp.exe" -S "lang:orig,abr,+acodec,+aext" -f %Quality% "%URL%" --ignore-errors --cookies-from-browser %DefaultBrowser% --write-thumbnail --write-description --write-info-json --sub-lang en --write-sub --write-auto-sub --output "%drive%:\YTDL.cmd\%%(uploader)s\%%(format_id)s\%%(title)s.[%%(upload_date)s].[%Quality%].[%%(id)s].%%(ext)s"
goto PostDownloadMenu

:QI
title %~n0 =[%drive%:\]= =[%URL%]= =[%Quality%]=.cmd
echo -----------------------------------------------------
"%~dp0yt-dlp.exe" -S "lang:orig,abr,+acodec,+aext" -f %Quality% "%URL%" --ignore-errors --cookies-from-browser %DefaultBrowser% --write-thumbnail --write-description --write-info-json --sub-lang en --write-sub --write-auto-sub --output "%drive%:\YTDL.cmd\%%(uploader)s\%%(format_id)s\%%(title)s.[%%(upload_date)s].[%Quality%].[%%(id)s].%%(ext)s"
goto QII

:QII
title %~n0 =[%drive%:\]= =[%URL%]= =[%QualityII%]=.cmd
echo -----------------------------------------------------
"%~dp0yt-dlp.exe" -S "lang:orig,abr,+acodec,+aext" -f %QualityII% "%URL%" --ignore-errors --cookies-from-browser %DefaultBrowser% --write-thumbnail --write-description --write-info-json --sub-lang en --write-sub --write-auto-sub --output "%drive%:\YTDL.cmd\%%(uploader)s\%%(format_id)s\%%(title)s.[%%(upload_date)s].[%QualityII%].[%%(id)s].%%(ext)s"
goto PostDownloadMenu

:QIII
set "DefaultFormatI=ba/b"
set "DefaultFormatII=bv*+ba/b"
title %~n0 =[%drive%:\]= =[%URL%]= =[%DefaultFormatI%]= =[%DefaultFormatII%]=.cmd
echo -----------------------------------------------------
"%~dp0yt-dlp.exe" -S "lang:orig,abr,+acodec,+aext" -f %DefaultFormatI% "%URL%" --ignore-errors --cookies-from-browser %DefaultBrowser% --write-thumbnail --write-description --write-info-json --sub-lang en --write-sub --write-auto-sub -o "%drive%:\YTDL.cmd\%%(uploader)s\%%(format_id)s\%%(title)s.[%%(upload_date)s].[%%(format_id)s].[%%(id)s].%%(ext)s"
"%~dp0yt-dlp.exe" -S "lang:orig,abr,+acodec,+aext" -f %DefaultFormatII% "%URL%" --ignore-errors --cookies-from-browser %DefaultBrowser% --write-thumbnail --write-description --write-info-json --sub-lang en --write-sub --write-auto-sub -o "%drive%:\YTDL.cmd\%%(uploader)s\%%(format_id)s\%%(title)s.[%%(upload_date)s].[%%(format_id)s].[%%(id)s].%%(ext)s"
goto PostDownloadMenu

:PostDownloadMenu
echo -----------------------------------------------------
echo Enter R to Restart
echo Enter RR to Redo
echo Enter E to Exit
echo Enter D to Delete
echo Enter U to Update yt-dlp.exe
echo Enter C to Clear Cache
echo Enter N to try without cookies (nsig fix)
set "do=_EMPTY_"
set /p "do="
if /i "%do%"=="R" goto YTDL.cmd
if /i "%do%"=="RR" goto QI
if /i "%do%"=="E" goto Exit
if /i "%do%"=="D" goto Del
if /i "%do%"=="U" goto Update
if /i "%do%"=="C" goto ClearCache
if /i "%do%"=="N" goto NoCookies
echo Invalid option. Try again.
goto PostDownloadMenu

:ClearCache
echo -----------------------------------------------------
echo Clearing yt-dlp.exe cache...
echo -----------------------------------------------------
"%~dp0yt-dlp.exe" --rm-cache-dir
echo -----------------------------------------------------
echo Cache cleared! Press any key to continue...
pause
goto YTDL.cmd

:NoCookies
cls
echo -----------------------------------------------------
echo Trying without cookies (using iOS/Android clients)...
echo -----------------------------------------------------
echo Please enter video URL
echo -----------------------------------------------------
set /p "URL=URL: "
echo -----------------------------------------------------
"%~dp0yt-dlp.exe" --ignore-errors --extractor-args "youtube:player_client=ios,android" -F "%URL%" && goto NoCookiesDownload

:NoCookiesDownload
echo -----------------------------------------------------
echo Please Enter desired video quality + audio quality
echo -----------------------------------------------------
set "Quality=_EMPTY_"
set "QualityII=_EMPTY_"
set /p "Quality=%ESC%[41m-f%ESC%[0m "
set /p "QualityII=%ESC%[41m-f%ESC%[0m "
if "%Quality%"=="_EMPTY_" if "%QualityII%"=="_EMPTY_" goto NoCookiesQIII
if "%QualityII%"=="_EMPTY_" goto NoCookiesQI_ONLY
goto NoCookiesQI

:NoCookiesQI_ONLY
title %~n0 =[%drive%:\]= =[%URL%]= =[%Quality%]=.cmd
echo -----------------------------------------------------
"%~dp0yt-dlp.exe" -S "lang:orig,abr,+acodec,+aext" -f %Quality% "%URL%" --ignore-errors --extractor-args "youtube:player_client=ios,android" --write-thumbnail --write-description --write-info-json --sub-lang en --write-sub --write-auto-sub --output "%drive%:\YTDL.cmd\%%(uploader)s\%%(format_id)s\%%(title)s.[%%(upload_date)s].[%%(format_id)s].[%%(id)s].%%(ext)s"
goto NoCookiesPostMenu

:NoCookiesQI
title %~n0 =[%drive%:\]= =[%URL%]= =[%Quality%]=.cmd
echo -----------------------------------------------------
"%~dp0yt-dlp.exe" -S "lang:orig,abr,+acodec,+aext" -f %Quality% "%URL%" --ignore-errors --extractor-args "youtube:player_client=ios,android" --write-thumbnail --write-description --write-info-json --sub-lang en --write-sub --write-auto-sub --output "%drive%:\YTDL.cmd\%%(uploader)s\%%(format_id)s\%%(title)s.[%%(upload_date)s].[%%(format_id)s].[%%(id)s].%%(ext)s"
goto NoCookiesQII

:NoCookiesQII
echo -----------------------------------------------------
"%~dp0yt-dlp.exe" -S "lang:orig,abr,+acodec,+aext" -f %QualityII% "%URL%" --ignore-errors --extractor-args "youtube:player_client=ios,android" --write-thumbnail --write-description --write-info-json --sub-lang en --write-sub --write-auto-sub --output "%drive%:\YTDL.cmd\%%(uploader)s\%%(format_id)s\%%(title)s.[%%(upload_date)s].[%%(format_id)s].[%%(id)s].%%(ext)s"
goto NoCookiesPostMenu

:NoCookiesQIII
echo -----------------------------------------------------
"%~dp0yt-dlp.exe" -S "lang:orig,abr,+acodec,+aext" -f "ba/b" "%URL%" --ignore-errors --extractor-args "youtube:player_client=ios,android" --write-thumbnail --write-description --write-info-json --sub-lang en --write-sub --write-auto-sub --output "%drive%:\YTDL.cmd\%%(uploader)s\%%(format_id)s\%%(title)s.[%%(upload_date)s].[%%(format_id)s].[%%(id)s].%%(ext)s"
"%~dp0yt-dlp.exe" -S "lang:orig,abr,+acodec,+aext" -f "bv*+ba/b" "%URL%" --ignore-errors --extractor-args "youtube:player_client=ios,android" --write-thumbnail --write-description --write-info-json --sub-lang en --write-sub --write-auto-sub --output "%drive%:\YTDL.cmd\%%(uploader)s\%%(format_id)s\%%(title)s.[%%(upload_date)s].[%%(format_id)s].[%%(id)s].%%(ext)s"
goto NoCookiesPostMenu

:NoCookiesPostMenu
echo -----------------------------------------------------
echo Enter R to Restart
echo Enter RR to Redo
echo Enter E to Exit
echo Enter D to Delete
set "do=_EMPTY_"
set /p "do="
if /i "%do%"=="R" goto YTDL.cmd
if /i "%do%"=="RR" goto NoCookiesQI
if /i "%do%"=="E" goto Exit
if /i "%do%"=="D" goto Del
echo Invalid option. Try again.
goto NoCookiesPostMenu