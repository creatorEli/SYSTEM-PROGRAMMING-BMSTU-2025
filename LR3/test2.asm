MYCODE SEGMENT 'CODE'
	       ASSUME CS:MYCODE, DS:MYCODE
	LET    DB     'A'
	PA     DW     ?
	start: 
	; Загрузка регистра сегмента данных
	       PUSH   CS
	       POP    DS
	; Вывод символа
	       MOV    DL , LET
	       CALL   PUTCH
	; Перевод строки
	       CALL   CRLF
	;Подготовка длинного адреса
	       LEA    BX , TESTP
	       MOV    PA , BX
	       MOV    PA + 2 , DS
	; Задание параметра
	       MOV    DL , 'B'
	       PUSH   DX
	; Дальний вызов
	       CALL   DWORD PTR CS:[PA]
	       POP    DX
	; Перевод строки
	       CALL   CRLF
	; Ожидание завершения программы
	       MOV    AH, 01H
	       INT    021H
	; Выход из программы
	       MOV    AL, 0               	;выход из пpогpаммы с возвpащением errorlevel 0
	       MOV    AH, 4CH
	; Активизация системной функции для завершения программы
	       INT    21H
	; Процедура перевода строки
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
	; Процедура для дальнего вызова
TESTP PROC FAR
	       MOV    BP , SP
	       MOV    DX , 4 + [BP]
	       MOV    AH , 02H
	       INT    021H
	       RETF
TESTP ENDP
	; Конец сегмента
mycode ENDS
END start