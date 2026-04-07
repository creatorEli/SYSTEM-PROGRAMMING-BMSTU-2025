; Мефодьев Илья Николаеивч ИУ5Ц-62Б Вариант 7 ЛР№6

CODEILYA SEGMENT 'CODE'
	         ASSUME CS:CODEILYA, DS:DTSEG
	         ASSUME SS:STSEG
DTSEG SEGMENT
	MES_1_1    DB 'Первый параметр верен = $'
	MES_1_2    DB 'Первый параметр неправильный!$'

	MES_2_1    DB 'Второй параметр есть!$'
	MES_2_2    DB 'Второй параметр отсутсвует!$'
	MES_0      DB 'Параметры отстутствуют!$'

	MES_3_0    DB 'Введенные значения параметров программы: $'
	MES_3_1    DB '1-й параметр - $'
	MES_3_2    DB '2-й параметр - $'

	FAMILY     DB 'Мефодьев'

	BUFER_1    DB 100h DUP('$')                               	; буфер для сохранения параметрa 1
	BUFER_2    DB 100h DUP('$')                               	; буфер для сохранения параметрa 2

	ADRESS_PSP DW 0                                           	; запишем сюда адрес префиксного сегмента
	COUNTER    DB 0                                           	; запишем сюда число символов в К.С.

DTSEG ENDS

STSEG SEGMENT
	      DB 800h DUP (?)	; задаём размер стека на 2 килобайт.
STSEG ENDS
	START:      
	; Загрузка сегментного регистра данных DS
	PUSH DTSEG
	POP  DS
					        	
	MOV AH, 62h                ; Функция DOS - получить адрес PSP
    INT 21h                    ; Возвращает в BX
    MOV ES, BX                 ; сохраним адрес на сегмент PSP
	MOV ADRESS_PSP, ES

	MOV BL, ES:[80h]           ; Длина командной строки

	MOV COUNTER, BL

; Проверка отсутствия параметров
	CMP    BL, 00H
	JE     ZERO_PARAMS

	MOV BX, 81h ; итератор для командной строки
	MOV SI, 0h ; итератор для буфера

	CALL PROBCLR ; пропускаем пробелы перед первым параметром

	MOV CL, COUNTER
	LOOPER_PARAM_1: ; записываем параметры без пробелов спереди в буфер

		MOV    DL, ES:[BX]
		
		CMP DL, ' ' ; до первого пробела - разделителя. Если такой есть - значит параметра 2. Иначе - всего 1 параметр
		JE FIRST_PARAM

		MOV    BUFER_1[SI], DL

		INC    SI                                                                 
		INC    BX
		DEC COUNTER

		LOOP LOOPER_PARAM_1


	FIRST_PARAM:

		PUSH BX
		;PUSH SI; сохраняем параметры цикла

		CALL CRLF

		MOV AX, DTSEG
		MOV DS, AX
		MOV ES, AX

		MOV CX, SI
		LEA DI, BUFER_1
		LEA SI, FAMILY

		CLD
		REPE CMPSB

		JE MY_FAMILY

		MOV AH, 09h
		LEA DX, MES_1_2
		INT 21h

	JMP FOR_SECOND_PARAM

	ZERO_PARAMS: ; сообщение об отсутсвии параметрв К.С.
		MOV    AH , 09H
	    LEA    DX, MES_0
	    INT    21H
		CALL   CRLF
		JMP    EXIT


	MY_FAMILY:
		MOV AH, 09h
		LEA DX, MES_1_1
		INT 21h

		LEA DX, BUFER_1
		INT 21h



	FOR_SECOND_PARAM:

	; восстанавливаем параметры цикла
	;POP SI ; iter for bufer 1 (do not need anymore)
	POP BX ; iter for cmd line
	MOV ES, ADRESS_PSP ; восстанавливаем адрес префиксного сегмента

	MOV SI, 0 ; итератор на второй буфер

	; пропускаем пробелы перед вторым параметром
	CALL PROBCLR

	MOV CL, COUNTER
	LOOPER_PARAM_2: ; записываем параметры без пробелов спереди в буфер

		MOV    DL, ES:[BX]

		CMP COUNTER, 0 ; проверка, что не осталось символов в к.с.
		JE CHECKED_SECOND_PARAM

		CMP DL, ' ' ; на случай, если параметров больше, чем 2
		JE CHECKED_SECOND_PARAM

		MOV    BUFER_2[SI], DL
                                                              	
		INC    BX
		INC    SI
		DEC COUNTER

		LOOP LOOPER_PARAM_2
	
	
	CHECKED_SECOND_PARAM:
	CALL CRLF
	CMP SI, 1
	JAE CORRECT_SECOND_PARAM ; Jmp если не меньше, т.е. минимум 1 символ + нуль-терминатор
		MOV AH, 09h
		LEA DX, MES_2_2
		INT 21h
	JMP FINAL

	CORRECT_SECOND_PARAM:
		MOV AH, 09h
		LEA DX, MES_2_1 
		INT 21h
	JMP FINAL


	FINAL: ; Выход из программы
	CALL CRLF
	CALL CRLF

; вывод введённых параметров
	MOV AH, 09h
	LEA DX, MES_3_0 
	INT 21h

	CALL CRLF
	
	LEA DX, MES_3_1 
	INT 21h

	LEA DX, BUFER_1
	INT 21h

	MOV CL, BUFER_2[0] ; проверка, если введён только один параметр
	CMP CL, '$'
	JE EXIT

	CALL CRLF
	
	LEA DX, MES_3_2
	INT 21h

	MOV AH, 09h
	LEA DX, BUFER_2
	INT 21h

	EXIT:

	CALL GETCH

	MOV  AL, 0
	MOV  AH, 4CH
	INT  21H


PROBCLR PROC ; процедура пропуска пробелов (если несколько)
	SKIP_SPACES_P:
		MOV DL, ES:[BX]
		CMP DL, ' '

		JNE RETURNN
		DEC COUNTER
		INC BX
		JMP SKIP_SPACES_P
	RETURNN:
	RET
PROBCLR ENDP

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

GETCH PROC
	            MOV  AH, 01H
	            INT  021H
	            RET
GETCH ENDP

CODEILYA ENDS
END START