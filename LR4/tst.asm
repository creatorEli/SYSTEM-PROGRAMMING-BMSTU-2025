.MODEL SMALL
.STACK 100h
.DATA
	start_char db 'A'                                             	; Начальный символ (русская "А")
	end_char   db 10                                              	; Количество символов для вывода
	newline    db 0Dh, 0Ah, '$'                                   	; Символы для перевода строки
	msg        db 'СИМВОЛ – Шестнадцатеричный код:', 0Dh, 0Ah, '$'
	output     db '  - $'                                         	; Шаблон для вывода

.CODE
main PROC
	; Инициализация сегмента данных
	            MOV  AX, @DATA
	            MOV  DS, AX

	; Вывод заголовка
	            MOV  AH, 09h
	            LEA  DX, msg
	            INT  21h

	; Настройка цикла
	            MOV  CL, end_char  	; Счётчик цикла (20 символов)
	            MOV  BL, start_char	; Текущий символ (начинаем с "А")

	print_loop: 
	; Вывод символа
	            MOV  AH, 02h       	; Функция DOS для вывода символа
	            MOV  DL, BL        	; Загружаем текущий символ
	            INT  21h           	; Выводим символ

	; Вывод разделителя " – "
	            MOV  AH, 09h
	            LEA  DX, output
	            INT  21h

	; Вывод шестнадцатеричного кода символа
	            MOV  AH, 02h       	; Функция DOS для вывода символа
	            MOV  DL, BL        	; Загружаем текущий символ
	            CALL print_hex     	; Выводим шестнадцатеричный код

	; Переход на новую строку
	            MOV  AH, 09h
	            LEA  DX, newline
	            INT  21h

	; Переход к следующему символу
	            INC  BL            	; Увеличиваем символ на 1
	            LOOP print_loop    	; Повторяем цикл

	; Завершение программы
	            MOV  AH, 4Ch
	            INT  21h
main ENDP

	; Процедура для вывода шестнадцатеричного кода символа
print_hex PROC
	            PUSH AX
	            PUSH BX
	            PUSH CX
	            PUSH DX

	; Преобразуем символ в шестнадцатеричный код
	            MOV  AL, BL        	; Загружаем символ в AL
	            MOV  AH, 0         	; Очищаем старшую часть AX
	            MOV  CX, 2         	; Количество цифр для вывода

	hex_loop:   
	            ROL  AX, 4         	; Сдвигаем старшие 4 бита в младшие
	            MOV  DL, AL        	; Копируем младшие 4 бита в DL
	            AND  DL, 0Fh       	; Оставляем только младшие 4 бита
	            ADD  DL, '0'       	; Преобразуем в ASCII
	            CMP  DL, '9'       	; Проверяем, является ли цифра больше 9
	            JBE  print_digit   	; Если нет, выводим
	            ADD  DL, 7         	; Корректируем для букв A-F

	print_digit:
	            MOV  AH, 02h       	; Функция DOS для вывода символа
	            INT  21h           	; Выводим цифру
	            LOOP hex_loop      	; Повторяем для следующей цифры

	; Вывод суффикса 'h'
	            MOV  DL, 'h'
	            MOV  AH, 02h
	            INT  21h

	            POP  DX
	            POP  CX
	            POP  BX
	            POP  AX
	            RET
print_hex ENDP

END main