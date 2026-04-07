CODEILYA SEGMENT 'CODE'
	         ASSUME CS:CODEILYA, DS:CODEILYA
	LET      DB     'А'                     	; задаем переменную, в которую будем записывать буквы
	START:   
	; Загрузка сегментного регистра данных DS
	         PUSH   CS
	         POP    DS
	; Очистка экрана - ДОП. ТРЕБОВАНИЕ.
	         CALL   CLRSCR

	; Вывод одного символа на экран
	         MOV    DL, LET
	         CALL   PUTCH
	; Перевод строки
	         CALL   CRLF

	; Задание параметра, можно и без доп. переменной обойтись
	         MOV    [LET] , 'Б'
	; Вывод второго символа на экран
	         MOV    DL, LET
	         CALL   PUTCH                   	; вызов процедуры вывода символа
	;Перевод строки
	         CALL   CRLF
	
	; Задание параметра
	         MOV    [LET] , 'В'
	; Вывод третьего символа на экран
	         MOV    DL, LET
	         CALL   PUTCH
	; Перевод строки
	         CALL   CRLF
	; Ожидание завершения программы

	; если введен символ кроме *, то перезапускаем.
	         CALL   GETCH



	; Очистка экрана - ДОП. ТРЕБОВАНИЕ.
	         CALL   CLRSCR
	; Выход из программы
	         MOV    AL, 0
	         MOV    AH, 4CH
	         INT    21H

	;функция очистки дисплея
CLRSCR PROC
	         MOV    AH, 06H                 	; Функция прокрутки экрана вверх
	         MOV    AL, 00H                 	; Количество строк для прокрутки (0 = весь экран)
	         MOV    BH, 07H                 	; Атрибут (цвет) для новых строк (07h = белый на чёрном)
	         MOV    CX, 0000H               	; Верхний левый угол экрана (строка 0, столбец 0)
	         MOV    DX, 184FH               	; Нижний правый угол экрана (строка 24, столбец 79)
	         INT    10H                     	; Вызов видеосервиса BIOS
	         RET
CLRSCR ENDP

	; Процедура переноса строки
CRLF PROC
	         MOV    DL , 10
	         CALL   PUTCH
	         MOV    DL , 13
	         CALL   PUTCH
	         RET
CRLF ENDP

	; Процедура вывод символа
PUTCH PROC NEAR
	         MOV    AH , 02H
	         INT    021H
	         RETN
PUTCH ENDP

	; Процедура ввода символа - нужна для ожидания ввода
GETCH PROC
	         MOV    AH, 01H
	         INT    021H
	         RET
GETCH ENDP

CODEILYA ENDS
END START

