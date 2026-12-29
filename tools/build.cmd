@echo off
setlocal
pushd "%~dp0.." || exit /b 1
if /i not "%VSCMD_ARG_TGT_ARCH%"=="x64" (
  echo Run from an x64 Native Tools Command Prompt with the Windows 11 SDK.
  exit /b 1
)
if not exist build mkdir build
pushd build || exit /b 1
set "FLAGS=/nologo /std:c++17 /utf-8 /MT /O2 /W4 /EHsc /DUNICODE /D_UNICODE /D_CRT_SECURE_NO_WARNINGS /I..\include"
for %%i in (mixer labtest owners route roundtrip cancel) do (
  cl %FLAGS% ..\tests\%%i.cpp /Fe:%%i.exe || exit /b 1
  .\%%i.exe || exit /b 1
)
cl %FLAGS% ..\examples\offline.cpp /Fe:offline.exe || exit /b 1
.\offline.exe || exit /b 1
cl %FLAGS% /DMA_DRY_LAB ..\src\apo.cpp ..\tests\effect.cpp ole32.lib advapi32.lib uuid.lib /Fe:effect.exe || exit /b 1
.\effect.exe || exit /b 1
rc /nologo /d MA_Capture /fo capture.res ..\src\version.rc || exit /b 1
rc /nologo /d MA_Send /fo send.res ..\src\version.rc || exit /b 1
cl %FLAGS% /LD ..\src\apo.cpp capture.res ole32.lib advapi32.lib uuid.lib /link /MANIFEST:NO /DEF:..\src\capture.def /out:MorphAudioCapture.dll || exit /b 1
cl %FLAGS% ..\src\send.cpp send.res ole32.lib uuid.lib /link /subsystem:windows /entry:wmainCRTStartup /out:MorphAudioSend.exe || exit /b 1
.\MorphAudioSend.exe --offline-test || exit /b 1
popd
popd
echo PASS MorphAudio Windows x64. No system changes made.
