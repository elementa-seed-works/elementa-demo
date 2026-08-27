@echo off
chcp 65001 > nul
setlocal

REM 조각난 APK를 하나로 합치고 헤드셋에 설치한다.
REM
REM APK가 890 MB라 git 파일 한도(100 MB)를 넘으므로 90 MB씩 열 조각으로
REM 나눠 두었다. 웹 데모가 WebGL 데이터를 다루는 방식과 같다.

cd /d "%~dp0"

echo [1/3] 조각을 합치는 중...
if not exist "Build\Elementa.apk.part0" (
  echo     조각 파일이 없다. 이 브랜치를 통째로 받았는지 확인해라.
  pause
  exit /b 1
)
copy /b "Build\Elementa.apk.part0" + "Build\Elementa.apk.part1" + "Build\Elementa.apk.part2" + "Build\Elementa.apk.part3" + "Build\Elementa.apk.part4" + "Build\Elementa.apk.part5" + "Build\Elementa.apk.part6" + "Build\Elementa.apk.part7" + "Build\Elementa.apk.part8" + "Build\Elementa.apk.part9" "Elementa.apk" > nul
if errorlevel 1 (
  echo     합치기 실패.
  pause
  exit /b 1
)

echo [2/3] 무결성 확인 중...
for /f "skip=1 tokens=1" %%H in ('certutil -hashfile "Elementa.apk" SHA256') do (
  if not defined GOT set "GOT=%%H"
)
set "WANT=3ff1dd7f765228bfba1ea0fe5623d6b8e2f53f4a540fd2a62fce670640132b75"
if /i not "%GOT%"=="%WANT%" (
  echo     해시가 다르다. 받은 파일이 손상됐다.
  echo     기대: %WANT%
  echo     실제: %GOT%
  pause
  exit /b 1
)
echo     정상.

echo [3/3] 헤드셋에 설치 중...
where adb > nul 2>&1
if errorlevel 1 (
  echo     adb가 PATH에 없다. SideQuest로 Elementa.apk 를 끌어다 놓아도 된다.
  echo     합쳐진 파일: %CD%\Elementa.apk
  pause
  exit /b 0
)
adb install -r "Elementa.apk"

echo.
echo 끝났다. 헤드셋 라이브러리에서 우상단 필터를 "알 수 없는 출처"로 바꿔라.
pause
