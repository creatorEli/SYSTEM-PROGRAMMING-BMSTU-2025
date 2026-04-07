; Мефодьев Илья Николаеивч ИУ5Ц-62Б Вариант 7 ЛР№7

CODEILYA SEGMENT 'CODE'
	         ASSUME CS:CODEILYA, DS:DTSEG
	         ASSUME SS:STSEG
DTSEG SEGMENT
	MES_0   DB 'Вводите четырехразрядные шестнадцатеричные цифры. Для завершения программы нажимите * $'	; Таблица перекодировки
	MES_1_1 DB 'Введите число в машинном представлении (HHHH): $'
	MES_2   DB 'Введён некорректный символ. Можно использовать только шестнадцатеричные цифры!$'
	VALUE   DW 0
	BUFER   DB 5h DUP('$')
	MES_3   DB 'Программа успешно завершена!$'
	MES_4   DB 'Исполнитель: Мефодьев Илья Николаевич ИУ5Ц-62Б Вариант №7$'                             	; буфер для сохранения параметрa 1

DTSEG ENDS

STSEG SEGMENT
	      DB 400h DUP (?)	; задаём размер стека на 1 килобайт.
STSEG ENDS
	START:      
	; Загрузка сегментного регистра данных DS
	PUSH DTSEG
	POP  DS

	CALL CLRSCR ; очистка дисплея

	LEA DX, MES_0 ; вывод информационного сообщения
	MOV AH, 09h
	INT 21h

	CALL CRLF
	CALL CRLF

	JMP START_CYCLE ; вводим по очереди коды, пока не введен символ *

	INCORRECT_INPUT: ; обработка некорректного ввода (симола кроме шестнадцатеричных цифер)
	CALL CRLF
    MOV AH, 09h
    LEA DX, MES_2
    INT 21h
					        	
	START_CYCLE: ; цикл ввода множества шестнадцатеричных чисел 
		CALL CRLF
		MOV AH, 09h; вывод информационного сообщения
    	LEA DX, MES_1_1
    	INT 21h

		; Настройка для ввода
		LEA DI, BUFER              ; DI - указатель на буфер
		MOV CX, 4 ; четырёхзначные числа вводим

		ONE_VALUE: ; цикл ввода символов в буфер, 
			CALL   GETCH ; вводим символ

			CMP AL, '*' ; проверка на завершение ввода
			JE END_WORDS

			CALL IF_HEX ; проверка на корректный ввод
			JC INCORRECT_INPUT

			MOV [DI], AL ; Записываем в буфер 
			INC DI ; Переход к следующей ячейке буфера

		LOOP ONE_VALUE

		MOV DL, '='; вывод разделителя
		CALL PUTCH

		LEA SI, BUFER ; переводим строку из буфера в шестнадцатеричное машинное представление 
		CALL STR_TO_HEX
		MOV VALUE, AX 

		CALL HEX_PRINT	; печатаем вновь число в шестнадцатеричном формате
		MOV DL, ' ' ; разделитель - пробел
		CALL PUTCH
		MOV AX, VALUE
		CALL DEC_PRINT	; печатаем десятеричный вид числа

	JMP START_CYCLE

	END_WORDS:

	EXIT: ; выход из программы
	CALL CRLF
	MOV AH, 09h; вывод информационного сообщения
    LEA DX, MES_3
    INT 21h
	CALL CRLF
	MOV AH, 09h; вывод информации об исполнителе
	LEA DX, MES_4
    INT 21h

	CALL GETCH

	CALL CLRSCR ; очистка дисплея
	MOV  AL, 0
	MOV  AH, 4CH
	INT  21H

	
CLRSCR PROC ;процедура очистки дисплея
	            MOV  AH, 06H                                                               	; функция прокрутки/очистки экрана
	            MOV  AL, 00H                                                               	; Количество строк для прокрутки (0 = весь экран)
	            MOV  BH, 07H                                                               	; Цвет для новых строк (07h = белый на чёрном)
	            MOV  CX, 0000H                                                             	; Нижний правый угол экрана (строка 24, столбец 79)
	            MOV  DX, 184FH                                                             	; Верхний левый угол экрана (строка 0, столбец 0)
	            INT  10H                                                                   	; Вызов видеосервиса BIOS

	            MOV  DL , 13                                                               	; перевод каретки в нулевое положение
	            CALL PUTCH
			   
	            RET
CLRSCR ENDP

	
CRLF PROC ; Процедура переноса строки
	            PUSH DX
	            PUSH AX
	            MOV  DL , 10
	            CALL PUTCH
	            MOV  DL , 13
	            CALL PUTCH
	            POP  AX
	            POP  DX
	            RET
CRLF ENDP

	
PUTCH PROC NEAR ; Процедура вывод символа из DL
	            MOV  AH , 02H
	            INT  021H
	            RETN
PUTCH ENDP

GETCH PROC ; процедура ввода символа. Сохраняет в AL
	            MOV  AH, 01H
	            INT  021H
	            RET
GETCH ENDP


	; Процедура преобразования шестнадцатеричной строки в число
	; Вход: DS:SI - указатель на строку (заканчивается '$' или 0)
	; Выход: AX - число, флаг CF=1 при ошибке
STR_TO_HEX PROC
	            XOR AX, AX        			; Обнуляем регистр результата
	            XOR CX, CX              	; Счетчик цифр
	            MOV BX, 16          		; Основание системы счисления

	HEX_LOOP:        
	            MOV  DL, [SI]        	; Загружаем символ
	            CMP  DL, '$'         	; Проверка конца строки
	            JE   HEX_DONE

	; Преобразуем символ в верхний регистр
	            CMP DL, 'a'
	            JB   NOT_LOWER
	            CMP  DL, 'f'
	            JA   NOT_LOWER
	            SUB  DL, 32          	; Преобразуем в верхний регистр
	NOT_LOWER:       

	; Проверяем что символ шестнадцатеричный (0-9, A-F)
	            CMP DL, '0'
	            JB   HEX_ERROR
	            CMP DL, '9'
	            JBE  IS_DIGITT

	            CMP DL, 'A'
	            JB   HEX_ERROR
	            CMP  DL, 'F'
	            JA   HEX_ERROR

	; Преобразуем букву A-F в значение 10-15
	            SUB DL, 55 ; 'A'=65 - 55 = 10
	            JMP  ADD_DIGIT

	IS_DIGITT:       
	; Преобразуем цифру 0-9 в значение 0-9
	            SUB DL, '0'

	ADD_DIGIT:  
	; Умножаем текущий результат на 16 и добавляем новую цифру
				PUSH DX
	            MUL BX              	; DX:AX = AX * 16
				POP DX
					 
	            ADD AX, DX          	; Добавляем новую цифру
	            JC   HEX_ERROR       	; Если переполнение

	            INC SI             	; Следующий символ
	            INC CX              	; Увеличиваем счетчик цифр
					
	            JMP  HEX_LOOP

	HEX_ERROR:       
	            STC                 	; Устанавливаем флаг ошибки
	            JMP  HEX_EXIT

	HEX_DONE:        
	            CMP CX, 0           	; Проверяем что была хотя бы одна цифра
	            JE   HEX_ERROR
	            CLC                  	; Сбрасываем флаг ошибки

	HEX_EXIT:        
	            RET
STR_TO_HEX ENDP

; печать четырехразрядного шестнадцатеричного числа. AX - число для вывода
HEX_PRINT PROC
	MOV BX, AX          	; Сохраняем число
	;CX = 4 из предыдущей функции STR_TO_HEX
	PRINT_DIGIT:      
	    ROL BX, 4            	; Циклический сдвиг влево на 4 бита
	    MOV DL, BL           	; Берем младшие 4 бита
		AND DL, 0Fh          	
    
	; Преобразуем в ASCII-символ
	    CMP DL, 10
	    JB   IS_DIGIT
	    ADD DL, 55 ; 'A'=65 - 55 = 10
	    JMP  PRINT_CHAR
	IS_DIGIT:         
	    ADD DL, '0'          	; 0-9
    
	PRINT_CHAR:       
	    CALL PUTCH 
	    LOOP PRINT_DIGIT

	MOV DL, 'h'
	CALL PUTCH
    
	RET
HEX_PRINT ENDP

DEC_PRINT PROC ; печать десятичного числа из AX

    MOV BX, 10         ; Основание системы
    XOR CX, CX         ; Обнуляем счетчик цифр

    TEST AX, AX; Проверка на ноль
    JNZ EXTRACT_DIGITS ; если не пройдена проверка (т.е. число не равно 0)
    MOV DL, '0'
	CALL PUTCH
    JMP DONE

EXTRACT_DIGITS:
    XOR DX, DX			; Обнуление dx
    DIV BX              ; AX = AX/10, DX = остаток
    PUSH DX            
    INC CX             ; Увеличиваем счетчик цифр
    TEST AX, AX
    JNZ EXTRACT_DIGITS

PRINT_DIGITS:
    POP DX              ; Извлекаем цифру из стека
    ADD DL, '0'         ; Преобразуем в ASCII
	CALL PUTCH
    LOOP PRINT_DIGITS

DONE:
    RET
DEC_PRINT ENDP

	
IF_HEX PROC ; процедура проверки на шестнадцатеричный символ
    CMP AL, '0'
    JB NOT_HEX     ; Если меньше '0'
    CMP AL, '9'
    JBE IS_HEX     ; Если между '0'-'9'
    
    CMP AL, 'A'
    JB NOT_HEX     ; Если меньше 'A'
    CMP AL, 'F'
    JBE IS_HEX     ; Если между 'A'-'F'
    
    CMP AL, 'a'
    JB NOT_HEX     ; Если меньше 'a'
    CMP AL, 'f'
    JBE IS_HEX     ; Если между 'a'-'f'
    
NOT_HEX:
    STC         ; Устанавливаем флаг ошибки (CF=1)
    RET

IS_HEX:
    CLC           ; Сбрасываем флаг ошибки (CF=0)
    RET
IF_HEX ENDP

CODEILYA ENDS
END START