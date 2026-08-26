@echo off
chcp 65001 >nul
setlocal

rem 유니티 WebGL 빌드는 file:// 로 열면 동작하지 않는다. 브라우저가 .data/.wasm 을
rem CORS 로 막기 때문이다. 그래서 간이 웹서버를 띄우고 그 주소로 연다.
rem 이 파일은 빌드 폴더(index.html 옆)에 함께 복사된다.

cd /d "%~dp0"

if not exist "index.html" (
  echo [오류] index.html 이 없습니다. 이 파일은 빌드 폴더 안에서 실행해야 합니다.
  pause
  exit /b 1
)

set PORT=8080
set URL=http://localhost:%PORT%

rem 파이썬을 먼저 찾는다. py 런처 → python 순.
where py >nul 2>&1 && (
  echo 서버를 띄웁니다: %URL%   (이 창을 닫으면 종료됩니다)
  start "" "%URL%"
  py -3 serve_webgl.py . --port %PORT%
  goto :eof
)

where python >nul 2>&1 && (
  echo 서버를 띄웁니다: %URL%   (이 창을 닫으면 종료됩니다)
  start "" "%URL%"
  python serve_webgl.py . --port %PORT%
  goto :eof
)

rem 파이썬이 없으면 Node 로 대신한다.
where npx >nul 2>&1 && (
  echo 파이썬이 없어 Node 로 띄웁니다: %URL%
  start "" "%URL%"
  npx --yes serve -l %PORT% .
  goto :eof
)

echo [오류] 파이썬도 Node 도 찾지 못했습니다.
echo.
echo  둘 중 하나를 설치한 뒤 다시 실행하세요.
echo    - Python:  https://www.python.org/downloads/
echo    - Node.js: https://nodejs.org/
echo.
echo  이미 설치했다면 설치 중 "Add to PATH" 를 켰는지 확인하세요.
pause
