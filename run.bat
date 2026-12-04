@echo off
title Gram Sahayak Web Server
echo ========================================================
echo   Starting Gram Sahayak Citizen Portal on IIS Express...
echo ========================================================
echo.
echo Opening browser at http://localhost:5000/Pages/Login.aspx
echo.

start http://localhost:5000/Pages/Login.aspx

"C:\Program Files\IIS Express\iisexpress.exe" /path:"%~dp0." /port:5000

pause
