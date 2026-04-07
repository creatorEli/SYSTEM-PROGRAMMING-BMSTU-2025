REM параметры %1 = Признак выдачи справки при выходе из программы ("Да" или "Нет") %2 - Необходимость очистки экрана перед новым вызовом меню программы. ("Да" или "Нет")

REM отключаем печать команд и очищаем консоль
echo off 
cls

REM echo %1
REM SET ifInform = %0

REM записываем значения параметров командного файла + сдвиг влево
SET IF_SHOW_INFORM=%1

shift

SET IF_CLEAR_CONSOLE=%1

REM GOTO menu
:menu
REM echo menu

REM если задали соотв. параметр запуска - очищаем консоль
IF (%IF_CLEAR_CONSOLE%)==(YES) CLS

REM печатаем меню программы
echo 1. Режим 1 - пустышка
echo 2. Режим 2 - выдача справки о программе.
echo 3. Режим 3 - функция CALL
echo 4. Режим 4 - пустышка
echo 5. Выход

REM ЗАПРОС НАЖАТИЯ КЛАВИШИ
be ask "Выберете пункт (1,2,3,4,5): " '12345' default=2 timeout=100

REM ВЕТВЛЕНИЕ
if ERRORLEVEL 5 goto 5
if ERRORLEVEL 4 goto 4
if ERRORLEVEL 3 goto 3
if ERRORLEVEL 2 goto 2
if ERRORLEVEL 1 goto 1
goto fin

REM различные режимы программы: первый и четвертый просто печатают свои номера.
:1
echo РЕЖИМ 1
pause
goto menu

REM печатаем справку о программе из другого файла
:2
echo РЕЖИМ 2 - справка о программе:
TYPE MY_HELP.bat
pause
goto menu

REM вызываем другой КФ при помощи функции CALL
:3
echo РЕЖИМ 3
call caller.bat
pause
goto menu

:4
echo РЕЖИМ 4
pause
goto menu

REM выходим из программы и, если задан соотв. параметр, печатаем справку о работе программы
:5  
IF (%IF_SHOW_INFORM%)==(YES) cls
echo РЕЖИМ 5 - выход из программы
IF (%IF_SHOW_INFORM%)==(YES) TYPE MY_HELP.bat


ECHO Завершение программы
pause