@ECHO OFF

REM create venv
py -3.10 -m venv .\.venv
IF %ERRORLEVEL% NEQ 0 (
	ECHO failed to create venv
	GOTO :BAD_END
)

REM activate venv
CALL .venv\Scripts\activate.bat
IF %ERRORLEVEL% NEQ 0 (
	ECHO failed to activate venv
	GOTO :BAD_END
)

REM check if pip is in the venv
WHERE pip | FINDSTR /N "\\PGS-Subtitle-Parser\\.venv\\Scripts\\pip" | FINDSTR /B "1:">NUL
IF %ERRORLEVEL% NEQ 0 (
	ECHO could not find pip in the right place
	GOTO :BAD_END_DEACTIVATE
)
ECHO pip is in the right place

REM check if python is in the venv
WHERE python | FINDSTR /N "\\PGS-Subtitle-Parser\\.venv\\Scripts\\python" | FINDSTR /B "1:">NUL
IF %ERRORLEVEL% NEQ 0 (
	ECHO could not find python in the right place
	GOTO :BAD_END_DEACTIVATE
)
ECHO python is in the right place

REM validate python version
python -c "import sys;exit(0 if sys.version_info.major == 3 and sys.version_info.minor >= 10 else 1)"
IF %ERRORLEVEL% NEQ 0 (
	ECHO invalid python version detected
	GOTO :BAD_END_DEACTIVATE
)
ECHO python version is correct

REM install reqs
pip install -r .\ffprobe\requirements.txt
pip install -r .\pgs\requirements.txt

REM deactivate 
CALL .venv\Scripts\deactivate.bat
ECHO setup complete
PAUSE
EXIT /B 0

:BAD_END_DEACTIVATE
call .venv\Scripts\deactivate.bat

:BAD_END
ECHO setup script terminated with error
EXIT /B 1