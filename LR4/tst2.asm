.MODEL SMALL
.STACK 100h
.DATA
	char db 'A'	; Символ 'A'
    hex_table db '0123456789ABCDEF'  ; Таблица для перекодировки
.CODE
main PROC
	; Инициализация сегмента данных
	          MOV  AX, @DATA
	          MOV  DS, AX

	; Загрузка символа
	          MOV  AL, char     	; Загрузить символ 'A' в AL (AL = 65 или 41h)

	; Вывод ASCII-кода в шестнадцатеричном виде
	          CALL print_hex

	; Завершение программы
	          MOV  AH, 4Ch
	          INT  21h
main ENDP

	; Процедура для вывода шестнадцатеричного кода
print_hex PROC
	          PUSH AX
	          PUSH BX
	          PUSH CX
	          PUSH DX

	; Загружаем адрес таблицы перекодировки
	          LEA  BX, hex_table

	; Преобразуем старший полубайт
	          MOV  AH, AL       	; Сохраняем AL в AH
	          SHR  AL, 4        	; Сдвигаем старший полубайт в младший
	          XLAT              	; Перекодируем в символ (0-F)
	          MOV  DL, AL       	; Загружаем результат в DL
	          MOV  AH, 02h      	; Функция DOS для вывода символа
	          INT  21h          	; Выводим старший полубайт

	; Преобразуем младший полубайт
	          MOV  AL, AH       	; Восстанавливаем AL
	          AND  AL, 0Fh      	; Оставляем младший полубайт
	          XLAT              	; Перекодируем в символ (0-F)
	          MOV  DL, AL       	; Загружаем результат в DL
	          MOV  AH, 02h      	; Функция DOS для вывода символа
	          INT  21h          	; Выводим младший полубайт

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