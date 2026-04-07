.MODEL SMALL
.STACK 100h

.DATA
	number dw 1A3Fh         	; Число для вывода (в hex)
	msg    db 'Hex число: $'

.CODE
main PROC
	                  mov  ax, @DATA
	                  mov  ds, ax
    
	; Вывод сообщения
	                  mov  ah, 09h
	                  lea  dx, msg
	                  int  21h
    
	; Вывод числа в hex
	                  mov  ax, number
	                  call print_hex_4digits
    
	; Завершение программы
	                  mov  ah, 4Ch
	                  int  21h
main ENDP

	; Вставьте сюда процедуру print_hex_4digits

	; Вход: AX - число для вывода
print_hex_4digits PROC
	                  push bx
	                  push cx
	                  push dx
    
	                  mov  bx, ax           	; Сохраняем число
	                  mov  cx, 4            	; 4 цифры
    
	print_digit:      
	                  rol  bx, 4            	; Циклический сдвиг влево на 4 бита
	                  mov  dl, bl           	; Берем младшие 4 бита
	                  and  dl, 0Fh          	; Изолируем 4 бита
    
	; Преобразуем в ASCII-символ
	                  cmp  dl, 10
	                  jb   is_digit
	                  add  dl, 'A'-10       	; A-F
	                  jmp  print_char
	is_digit:         
	                  add  dl, '0'          	; 0-9
    
	print_char:       
	                  mov  ah, 02h          	; Функция вывода символа
	                  int  21h
    
	                  loop print_digit
    
	                  pop  dx
	                  pop  cx
	                  pop  bx
	                  ret
print_hex_4digits ENDP

END main