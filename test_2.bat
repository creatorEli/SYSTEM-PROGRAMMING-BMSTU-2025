echo off
:menu
cls
echo A. One
echo B. Two
echo C. Exit
REM ЗАПРОС НАЖАТИЯ КЛАВИШИ
choice /C:abc  /S   Введите номер пункта меню
REM ВЕТВЛЕНИЕ
Set met=p%ERRORLEVEL%
goto %met%
:p1
echo a
pause
goto menu
:p2
echo b
pause
goto menu
:p3
echo c
pause
goto fin
:fin
ECHO Завершение программы