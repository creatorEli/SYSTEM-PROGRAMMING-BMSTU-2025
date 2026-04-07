; Мефодьев Илья Николаеивч ИУ5Ц-62Б Вариант 7 ЛР№4
CODEILYA SEGMENT 'CODE'
	            ASSUME CS:CODEILYA, DS:CODEILYA
	START_CHAR  DB     'А'                                                                   	; Начальный символ
	END_CHAR    DB     20                                                                    	; Количество символов для вывода
	OUTPUT      db     ' - $'                                                                	; Шаблон для вывода
	HEX_TABLE   db     '0123456789ABCDEF'                                                    	; Таблица перекодировки
	MESSAGE     DB     'Введите символ, для вывода новой таблицы (* - выход из программы): $'

	START:      
	; Загрузка сегментного регистра данных DS
	            PUSH   CS
	            POP    DS
	START_TABLE:
	; Очистка экрана - ДОП. ТРЕБОВАНИЕ.
	            CALL   CLRSCR
	
	; Настройка цикла
	            MOV    CL, END_CHAR                                                          	; Счётчик цикла (20 символов)
	            MOV    BL, START_CHAR                                                        	; Текущий символ (начинаем с "А")

	LOOPER:     
			   
	; Вывод непосредственно символа
	            MOV    DL, BL
	            CALL   PUTCH

	; Вывод разделителя
	            MOV    AH, 09h
	            LEA    DX, OUTPUT
	            INT    21h

	; Вывод шестнадцатеричного кода символа (вызов процедуры)
	            MOV    AL, BL
	            CALL   HEX

	;Перевод строки
	            CALL   CRLF

	; Переход к следующей итерации
	            INC    BL
	            LOOP   LOOPER

	; Вывод сообщения
	            MOV    AH, 09h
	            LEA    DX, MESSAGE
	            INT    21h

	; вводим новый символ для новой таблицы. Если символ * - то завершаем программу
	            CALL   GETCH

	            CMP    AL, '*'
	            JE     FINISH

	            MOV    START_CHAR, AL
	            JNE    START_TABLE

	FINISH:     
	; Очистка экрана - ДОП. ТРЕБОВАНИЕ.
	            CALL   CLRSCR


	; Выход из программы
	            MOV    AL, 5
	            MOV    AH, 4CH
	            INT    21H





	;процедура очистки дисплея
CLRSCR PROC
	            MOV    AH, 06H                                                               	; функция прокрутки/очистки экрана
	            MOV    AL, 00H                                                               	; Количество строк для прокрутки (0 = весь экран)
	            MOV    BH, 07H                                                               	; Цвет для новых строк (07h = белый на чёрном)
	            MOV    CX, 0000H                                                             	; Нижний правый угол экрана (строка 24, столбец 79)
	            MOV    DX, 184FH                                                             	; Верхний левый угол экрана (строка 0, столбец 0)
	            INT    10H                                                                   	; Вызов видеосервиса BIOS

	            MOV    DL , 13                                                               	; перевод каретки в нулевое положение
	            CALL   PUTCH
			   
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
	            MOV    CH, AL                                                                	; Сохраняем AL в СH  - ОШИБКА - сохранять в AH нельзя
	            SHR    AL, 4                                                                 	; Сдвигаем старший полубайт в младший
	            XLAT                                                                         	; Перекодируем в символ (0-F)
	; Печатаем его
	            MOV    DL, AL
	            CALL   PUTCH

	; Преобразуем младший полубайт
	            MOV    AL, CH                                                                	; Восстанавливаем AL
	            AND    AX, 0Fh                                                               	; Оставляем младший полубайт
	            XLAT                                                                         	; Перекодируем в символ (0-F)
	; и печатаем его
	            MOV    DL, AL
	            CALL   PUTCH

	; Вывод суффикса 'h'
	            MOV    DL, 'h'
	            CALL   PUTCH

	; восстанавливаем все регистры
	            POP    DX
	            POP    CX
	            POP    BX
	            POP    AX
	            RET
HEX ENDP

CODEILYA ENDS
END START