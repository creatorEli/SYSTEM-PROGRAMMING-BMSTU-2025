.MODEL SMALL
.STACK 100h
.DATA
	buffer DB 255	; Максимальная длина строки (255 символов)
	       DB ?  	; Фактическая длина введённой строки (заполнит DOS)
           DB 255 DUP(?) ; Место для строки (заканчивается символом 0Dh)
.CODE
main PROC
	     MOV AX, @DATA
	     MOV DS, AX
    
	; Ввод строки
	     MOV AH, 0Ah
	     LEA DX, buffer
	     INT 21h

	; ВЫВОД строки
	     MOV AH, 09h
	     LEA DX, buffer
	     INT 21h

    
	; Теперь в buffer+2 - введённая строка, заканчивается 0Dh (Enter)
    
	     MOV AH, 4Ch
	     INT 21h
main ENDP
END main




 ; Вывод введенной строки
    ; Для этого нужно заменить символ возврата каретки (0Dh) на '$'
    mov si, offset BUFER + 1  ; Адрес байта с длиной строки
    mov bl, [si]               ; Получаем длину строки
    xor bh, bh
    mov [bx + BUFER + 2], '$' ; Заменяем 0Dh на '$'

    mov ah, 09h
    lea dx, BUFER + 2         ; Адрес начала строки
    int 21h