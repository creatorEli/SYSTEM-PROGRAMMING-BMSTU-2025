; Мефодьев Илья Николаеивч ИУ5Ц-62Б Вариант 7 ЛР№5

; $ - end of line
; * - end of all input

CODEILYA SEGMENT 'CODE'
	         ASSUME CS:CODEILYA, DS:DTSEG
	         ASSUME SS:STSEG
DTSEG SEGMENT
	MAX_WORDS     DB 10
	;MAX_SYMBOLS DB 20                                                    	; Шаблон для вывода
	HEX_TABLE     db '0123456789ABCDEF'                                    	; Таблица перекодировки
	MESSAGE1      DB 'ВВЕДИТЕ ПОСИМВОЛЬНО СЛОВА. КОНЕЦ СТРОКИ - СИМВОЛ $'
	MESSAGE2      DB 'КОНЕЦ ВВОДА СТРОК И ЗАВЕРШЕНИЕ ПРОГРАММЫ - СИМВОЛ *$'
	MESSAGE3      DB 'МАКСИМАЛЬНОЕ ЧИСЛО СИМВОЛОВ В СЛОВЕ = 20$'
	MESSAGE4      DB 'МАКСИМАЛЬНОЕ ЧИСЛО СТРОК = 10$'
	BUFER         DB 20 DUP('$')                                           	; буфер для ввода строки
	OUTPUT        DB ' = $'
	COUNT_SYMBOLS DB 0                                                     	; задаем разделитель для печати в требуемом формате.

DTSEG ENDS

STSEG SEGMENT
	      DB 400h DUP (?)	; задаём размер стека на 1 килобайт.
STSEG ENDS
	START:      
	; Загрузка сегментного регистра данных DS
	PUSH DTSEG
	POP  DS
					            
	CALL   CLRSCR ; очистка экрана

	; Вывод строк-инструкций
    MOV AH, 09h
    LEA DX, MESSAGE1
    INT 21h
	MOV DL, '$' ; допечатываем символ $
	CALL PUTCH
	CALL CRLF

	MOV AH, 09h
    LEA DX, MESSAGE2
    INT 21h    
	CALL CRLF

	LEA DX, MESSAGE3
    INT 21h
	CALL CRLF

	LEA DX, MESSAGE4
    INT 21h
	CALL CRLF

MOV CL, MAX_WORDS

LOOPER_WORDS: ; цикл ввода строк

	PUSH CX

	; Настройка для ввода
	LEA DI, BUFER              ; DI - указатель на буфер
    MOV CX, 20                 ; Максималчьная длина 

	LOOPER_SYMBOLS: ; цикл ввода символов в буфер, 

		;CMP CX, 1
		;JE LOOPER_SYMBOLS

	 	CALL   GETCH ; вводим символ
		INC COUNT_SYMBOLS

		CMP AL, '*'
		JE END_WORDS

		CMP    AL, '$' ;  проверка на указанный конец-строки
	    JE     END_SYMBOLS

    	CMP AL, 08h	 	; Проверка на Backspace (08h)
    	JNE NO_BS ; Если не был нажат Backspace, то продолжаем итерацию
 
		DEC DI ; Иначе переходим на предыдущую ячейку буфера и снова заполняем её.
		JMP LOOPER_SYMBOLS 

		NO_BS:

    	CMP AL, 0Dh		; Проверка на Enter (0Dh)
    	JE END_SYMBOLS ; никак не сохраняем в буфере, считаем, что Enter равнозначен $

		; Сохранение символа в буфере
    	MOV [DI], AL
    	INC DI ; Переход к следующей ячейке буфера
    	DEC CX ; уменьшаем на единицу итератор для ограничения числа введенных символов

    	JZ OVER_SYMBOLS               ; Если буфер заполнен

		JMP LOOPER_SYMBOLS


		;handle_enter: ; Просто продолжаем ввод, поскольку по заданию конец ввода строки - символ $
		;	jmp LOOPER_SYMBOLS

    	;handle_backspace: ; Аналогично, ибо нету требования на обработку backspace
		;	jmp LOOPER_SYMBOLS 
		
    	OVER_SYMBOLS: ; Выводим строку " = " если буфер переполнен
			MOV AH, 09h
			LEA DX, OUTPUT
			INT 21H

		END_SYMBOLS:
			
			; Добавляем терминатор строки
    		MOV BYTE PTR [DI], '$'


			 ;Вывод введенной строки посимвольно в шестнадцатеричном представлении
			MOV AH, 09h
			LEA DX, OUTPUT
			INT 21H

			LEA DI, BUFER              ; DI - указатель на буфер - переставляем итератор в начало буфера
    		;MOV CX, 19                 ; Максимальная длина (чтобы оставить место для '$')

		PRINT_SYBMOLS_HEX:
			MOV DX, [DI]	

			CMP DL, '$' ;  проверка на указанный конец-строки ($)
	    	JE END_SYMBOLS_HEX

			MOV AX, DX	
			CALL HEX

			MOV DL, ' '
			CALL PUTCH

			INC DI
			
			JMP PRINT_SYBMOLS_HEX

		END_SYMBOLS_HEX:

	CALL CRLF
	
	POP CX
	LOOP LOOPER_WORDS

END_WORDS:

		CALL CLRSCR
			
	; Выход из программы
	            MOV  AL, 0
	            MOV  AH, 4CH
	            INT  21H





	;процедура очистки дисплея
CLRSCR PROC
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

	; Процедура переноса строки
CRLF PROC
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

	; Процедура вывод символа
PUTCH PROC NEAR
	            MOV  AH , 02H
	            INT  021H
	            RETN
PUTCH ENDP

	; Процедура ввода символа, сохраняется в AL
GETCH PROC
	            MOV  AH, 01H
	            INT  021H
	            RET
GETCH ENDP

	; процедура печати шестнадцатеричного значения
HEX PROC
	; сохраняем значения всех регистров
	            PUSH AX
	            PUSH BX
	            PUSH CX
	            PUSH DX

	; Загружаем адрес таблицы перекодировки
	            LEA  BX, HEX_TABLE

	; Преобразуем старший полубайт
	            MOV  CH, AL                                                                	; Сохраняем AL в СH  - ОШИБКА - сохранять в AH нельзя
	            SHR  AL, 4                                                                 	; Сдвигаем старший полубайт в младший
	            XLAT                                                                       	; Перекодируем в символ (0-F)
	; Печатаем его
	            MOV  DL, AL
	            CALL PUTCH

	; Преобразуем младший полубайт
	            MOV  AL, CH                                                                	; Восстанавливаем AL
	            AND  AX, 0Fh                                                               	; Оставляем младший полубайт
	            XLAT                                                                       	; Перекодируем в символ (0-F)
	; и печатаем его
	            MOV  DL, AL
	            CALL PUTCH

	; Вывод суффикса 'h'
	            MOV  DL, 'h'
	            CALL PUTCH

	; восстанавливаем все регистры
	            POP  DX
	            POP  CX
	            POP  BX
	            POP  AX
	            RET
HEX ENDP

CODEILYA ENDS
END START