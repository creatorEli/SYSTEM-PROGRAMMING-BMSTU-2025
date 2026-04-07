CODEILYA SEGMENT 'CODE'
	         ASSUME CS:CODEILYA, DS:CODEILYA
	LET      DB     'А'
	hex      DB     '0123456789ABCDEF'      	; Таблица перекодировки
	String   db     ' $',0
	START:   
	
	; XLAT
	         PUSH   DS
	         POP    ES
	         LEA    DI, String              	; Строка для копирования String
	         mov    bx, OFFSET hex          	; Указатель DS:BX на таблицу
	         mov    ax, 0FAAh               	; Число ддля перевода в AX
	         mov    cx, 2                   	; Число байтов 2 – параметр цикла
	loop1:   xchg   ah, al                  	; Байты выводятся в обратном порядке
	         push   ax                      	; Сохраняем исходное
	         shr    al, 1                   	; Сдвигаем вправо на 4 разряда
	         shr    al, 1
	         shr    al, 1
	         shr    al, 1
	         xlat                           	; Получить ASCII код в AL
	         stosb                          	; Копируем в строку String (DS:[DI]) и DI++
	         pop    ax                      	; Восстанавливаем число
	         push   ax                      	; И сохраняем снова
	         and    al, 00001111b           	; Маскируем старшую шест. цифру
	         xlat                           	; Получить ASCII код в AL
	         stosb                          	; Копируем в строку String (DS:[DI]) и DI++
	         pop    ax                      	;Восстанавливаем число

	         loop   loop1                   	; Переходим к младшему байту (он был первым)
	         mov    ax, 'h'                 	; добавляем 'h' в AX
	         stosw                          	; копируем два байта (h и 0) в строку
	; заменой порядка в памяти
	; Выводим строку на экран
	         MOV    AH, 09H
	         LEA    DX, STRING
	         INT    021H
             

CODEILYA ENDS
END START

