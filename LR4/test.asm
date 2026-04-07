; Мефодьев Илья Николаеивч ИУ5Ц-62Б Вариант 7 ЛР№4
CODEILYA SEGMENT 'CODE'
	           ASSUME CS:CODEILYA, DS:CODEILYA
	START_CHAR DB     'A'                     	; Начальный символ
	END_CHAR   DB     20                      	; Количество символов для вывода
	OUTPUT     db     ' - $'                  	; Шаблон для вывода
	HEX_TABLE  db     '0123456789ABCDEF'      	; Таблица перекодировки

	START:     
	; Загрузка сегментного регистра данных DS
	           PUSH   CS
	           POP    DS
	
	; input symbol
	           CALL   GETCH
               
	           CMP    AL, 'D'
	           JE     is_D

	; Вывод символа при условии не D
	           CALL   CRLF
	           MOV    DL, AL
	           CALL   PUTCH

	is_D:      
	           CALL   CRLF
	; Выход из программы\
	           MOV    AL, 0
	           MOV    AH, 4CH
	           INT    21H


	;процедура очистки дисплея
CLRSCR PROC
	           MOV    AH, 06H                 	; функция ввода строки
	           MOV    AL, 00H                 	; Количество строк для прокрутки (0 = весь экран)
	           MOV    BH, 07H                 	; Атрибут (цвет) для новых строк (07h = белый на чёрном)
	           MOV    CX, 0000H               	; Верхний левый угол экрана (строка 0, столбец 0)
	           MOV    DX, 184FH               	; Нижний правый угол экрана (строка 24, столбец 79)
	           INT    10H                     	; Вызов видеосервиса BIOS
	           RET
CLRSCR ENDP

	; Процедура переноса строки
CRLF PROC
	           PUSH   DX
	           PUSH   AX
	           MOV    DL , 10
	           CALL   PUTCH
	           MOV    DL , 13
	           CALL   PUTCH
	           POP    AX
	           POP    DX
	           RET
CRLF ENDP

	; Процедура вывод символа
PUTCH PROC NEAR
	           MOV    AH , 02H
	           INT    021H
	           RETN
PUTCH ENDP

	; Процедура ввода символа, сохраняется в AL
GETCH PROC
	           MOV    AH, 01H
	           INT    021H
	           RET
GETCH ENDP

	; процедура печати шестнадцатеричного значения
HEX PROC
	; сохраняем значения всех регистров
	           PUSH   AX
	           PUSH   BX
	           PUSH   CX
	           PUSH   DX

	; Загружаем адрес таблицы перекодировки
	           LEA    BX, HEX_TABLE

	; Преобразуем старший полубайт
	           MOV    CH, AL                  	; Сохраняем AL в AH  - ОШИБКА - сохранять в CH
	           SHR    AL, 4                   	; Сдвигаем старший полубайт в младший
	           XLAT                           	; Перекодируем в символ (0-F)
	; Печатаем его
	           MOV    DL, AL
	           MOV    AH, 02h
	           INT    21h

	; Преобразуем младший полубайт
	           MOV    AL, CH                  	; Восстанавливаем AL
	           AND    AL, 0Fh                 	; Оставляем младший полубайт
	           XLAT                           	; Перекодируем в символ (0-F)
	; и печатаем его
	           MOV    DL, AL
	           MOV    AH, 02h
	           INT    21h

	; Вывод суффикса 'h'
	           MOV    DL, 'h'
	           MOV    AH, 02h
	           INT    21h

	; восстанавливаем все регистры
	           POP    DX
	           POP    CX
	           POP    BX
	           POP    AX
	           RET
HEX ENDP

CODEILYA ENDS
END START