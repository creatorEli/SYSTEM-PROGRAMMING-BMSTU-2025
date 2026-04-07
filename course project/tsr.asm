; tsr.asm

; ���ઠ:
;  tasm.exe /l tsr.asm
;  tlink /t /x tsr.obj

; �ᯮ���⥫�:
;  ���� ��. �.�. ��㬠��, ��5�-62�, 2025 �.
;   ��䮤쥢 �.�.

CODE SEGMENT	'CODE'
	                        ASSUME CS:CODE, DS:CODE
	                        ORG    100h                                                                                     	; ��窠 �室�
	START:                  
	; ���室 � ��� ���樠����樨
	                        JMP    INIT
	
	; ������
	WHAT_REPLACE            DB     '��㪥�������뢠�஫�����ᬨ���qwertyuiopasdfghjklzxcvbnm'                             	; ᯨ᮪ ᨬ����� �� ������
	REPLACE_WITH            DB     '	��������������������������������QWERTYUIOPASDFGHJKLZXCVBNM'
	REPLACE_LENGTH          EQU    $-WHAT_REPLACE                                                                           	; ����� ��ப� WHAT_REPLACE
	REPLACE_ENABLED         DB     0                                                                                        	; 䫠� �㭪樨 ������ �����
	WHAT_TRANSLATE          DB     'KVYJG'                                                                                  	;ᨬ���� ��� ������ (����� �� ����. �᪫����)
	TO_TRANSLATE            DB     '�����'                                                                                  	;ᨬ���� �� ����� �㤥� ��� ������
	TRANSLATE_LENGTH        EQU    $-TO_TRANSLATE                                                                           	; ����� ��ப� WHAT_TRANSLATE
	IF_TRANSLATE            DB     0                                                                                        	; 䫠� �㭪樨 ��ॢ���
	
	IF_PRINT_SIGN           DB     0                                                                                        	; 䫠� �㭪樨 �뢮�� ���ଠ樨 �� ����
	IF_CURSIVE              DB     0                                                                                        	; 䫠� ��ॢ��� ᨬ���� � ���ᨢ

	CURSIVE_SYMBOL          DB     00000000b
	                        DB     00000000b
	                        DB     00000000b
	                        DB     11111111b
	                        DB     11111111b
	                        DB     11000011b
	                        DB     11000011b
	                        DB     11000011b
	                        DB     11111110b
	                        DB     11000011b
	                        DB     11000011b
	                        DB     11111111b
	                        DB     11111111b
	                        DB     00000000b
	                        DB     00000000b
	                        DB     00000000b
	
	CHAR_CURSIVE            DB     '�'                                                                                      	; ᨬ��� ��� ������
	SAVED_SYMBOL            DB     16 dup(0FFh)                                                                             	; ��६����� ��� �࠭���� ��ண� ᨬ����
	
	TRUE                    EQU    0FFh                                                                                     	; ����⠭� ��⨭����
	SAVEINT9_OFF            DW     ?                                                                                        	; ���� ��ண� ��ࠡ��稪� INT 9h
	SAVEINT9_SEGM           DW     ?                                                                                        	; ᥣ���� ��ண� ��ࠡ��稪� INT 9h
	SAVEINT1C_OFF           DW     ?                                                                                        	; ���� ��ண� ��ࠡ��稪� INT 1Ch
	SAVEINT1C_SEGM          DW     ?                                                                                        	; ᥣ���� ��ண� ��ࠡ��稪� INT 1Ch
	SAVEINT2F_OFF           DW     ?                                                                                        	; ���� ��ண� ��ࠡ��稪� INT 2Fh
	SAVEINT2F_SEGM          DW     ?                                                                                        	; ᥣ���� ��ண� ��ࠡ��稪� INT 2Fh
	
	IF_UNLOAD_TSR           DB     0                                                                                        	; 1 - ���㧨�� १�����
	IF_NOT_UNLOAD_TSR       DB     0                                                                                        	; 1 - �� ����㦠��
	COUNTER                 DW     0                                                                                        	; ����稪 ��� �६��� ��। ������ �ࠢ�� �� ����
	PRINT_DELAY             EQU    7                                                                                        	;����প� ��। �뢮��� "������" � ᥪ㭤��
	PRINT_POSITION          DW     2                                                                                        	;��������� ������ �� ��࠭�. 0 - ����, 1 - 業��, 2 - ���
	
	LINE_1                  DB     179, '            ��䮤쥢 �.�.                  ', 179
	LINE_1_LENGTH           EQU    $-LINE_1
	LINE_2                  DB     179, '              ��5�-62�                     ', 179
	LINE_2_LENGTH           EQU    $-LINE_2
	LINE_3                  DB     179, '              ��ਠ�� 7                    ', 179
	LINE_3_LENGTH           EQU    $-LINE_3
	HELP                    DB     '>tsr.com [/?]', 10, 13
	                        DB     ' [/?] - �뢮� ������ �ࠢ��', 10, 13
	                        DB     '  F3  - �뢮� ��� � ��㯯� �� ⠩���� � ���� ��࠭�', 10, 13
	                        DB     '  F4  - ����祭�� � �⪫�祭�� ���ᨢ���� �뢮�� ���᪮�� ᨬ���� �', 10, 13
	                        DB     '  F5  - ����祭�� � �⪫�祭�� ���筮� ���䨪�樨 ����������(KVYJG -> �����)', 10, 13
	                        DB     '  F6  - ����祭�� � �⪫�祭�� ०��� ������ ������ ᨬ����� �� �ய���', 10, 13
			
	HELP_LENGTH             EQU    $-HELP
	ERROR_CL_MSG            DB     '�訡�� ��ࠬ��஢ ���������� ��ப�', 10, 13
	ERROR_CL_MSG_LENGTH     EQU    $-ERROR_CL_MSG
	
	TABLE_TOP               DB     218, LINE_1_LENGTH-2 dup (196), 191
	TABLE_TOP_LENGTH        EQU    $-TABLE_TOP
	TABLE_BOTTOM            DB     192, LINE_1_LENGTH-2 dup (196), 217
	TABLE_BOTTOM_LENGTH     EQU    $-TABLE_BOTTOM
	
	; ᮮ�饭��
	MSG_INSTALLED           DB     '�������� ����㦥�!$'
	MSG_INSTALLED_ALREADY   DB     '�������� 㦥 ����㦥�$'
	MSG_NE_MEM              DB     '�������筮 �����$'
	MSG_NOT_INSTALLED       DB     '�� 㤠���� ����㧨�� १�����$'
	
	MSG_REMOVED             DB     '�������� ���㦥�!$'
	MSG_REMOVED_LENGTH      EQU    $-MSG_REMOVED
	
	MSG_NOT_REMOVED         DB     '�� 㤠���� ���㧨�� १�����!$'
	MSG_NOT_REMOVED_LEN     EQU    $-MSG_NOT_REMOVED
	
	F3_TEXT                 DB     'F3'
	F4_TEXT                 DB     'F4'
	F5_TEXT                 DB     'F5'
	F6_TEXT                 DB     'F6'
	FX_LENGTH               EQU    $-F6_TEXT
	
	;�㭪�� ��� ������樨 ������ �㭪樮������ ������
CHANGE_FX PROC
	                        PUSH   AX
	                        PUSH   BX
	                        PUSH   CX
	                        PUSH   DX
	                        PUSH   BP
	                        PUSH   ES
	                        XOR    BX, BX
		
	                        MOV    AH, 03h
	                        INT    10h
	                        PUSH   DX
		
	                        PUSH   CS
	                        POP    ES
		
	CHECK_F3:               
	                        LEA    BP, F3_TEXT                                                                              	; ����
	                        MOV    CX, FX_LENGTH                                                                            	; ������ ��ப�
	                        MOV    BH, 0                                                                                    	; ��࠭��
	                        MOV    DH, 0                                                                                    	; ���ப�
	                        MOV    DL, 78                                                                                   	; �⮫���
	                        MOV    AX, 1301h                                                                                	; �뢮��� ��ப�
		
	                        CMP    IF_PRINT_SIGN, TRUE
	                        JE     GREEN_F3
		
	RED_F3:                 
	                        MOV    BL, 01001111b                                                                            	; 梥�
	                        INT    10h
	                        JMP    CHECK_F4
		
	GREEN_F3:               
	                        LEA    BP, F3_TEXT
	                        MOV    BL, 00101111b
	                        INT    10h
			
	CHECK_F4:               
	                        LEA    BP, F4_TEXT
	                        MOV    CX, FX_LENGTH
	                        MOV    BH, 0
	                        MOV    DH, 1
	                        MOV    DL, 78
	                        MOV    AX, 1301h
		
	                        CMP    IF_CURSIVE, TRUE
	                        JE     GREEN_F4
		
	RED_F4:                 
	                        MOV    BL, 01001111b
	                        INT    10h
	                        JMP    CHECK_F5
		
	GREEN_F4:               
	                        MOV    BL, 00101111b
	                        INT    10h
		
	CHECK_F5:               
	                        LEA    BP, F5_TEXT
	                        MOV    CX, FX_LENGTH
	                        MOV    BH, 0
	                        MOV    DH, 2
	                        MOV    DL, 78
	                        MOV    AX, 1301h
		
	                        CMP    IF_TRANSLATE, TRUE
	                        JE     GREEN_F5
		
	RED_F5:                 
	                        MOV    BL, 01001111b
	                        INT    10h
	                        JMP    CHECK_F6
		
	GREEN_F5:               
	                        MOV    BL, 00101111b
	                        INT    10h
			
	CHECK_F6:               
	                        LEA    BP, F6_TEXT
	                        MOV    CX, FX_LENGTH
	                        MOV    BH, 0
	                        MOV    DH, 3
	                        MOV    DL, 78
	                        MOV    AX, 1301h
		
	                        CMP    REPLACE_ENABLED, TRUE
	                        JE     GREEN_F6
		
	RED_F6:                 
	                        MOV    BL, 01001111b
	                        INT    10h
	                        JMP    OUT_FX
		
	GREEN_F6:               
	                        MOV    BL, 00101111b
	                        INT    10h
			
	OUT_FX:                 
	                        POP    DX
	                        MOV    AH, 02h
	                        INT    10h
		
	                        POP    ES
	                        POP    BP
	                        POP    DX
	                        POP    CX
	                        POP    BX
	                        POP    AX
	                        RET
CHANGE_FX ENDP
	
	;���� ��ࠡ��稪
NEWINT9 PROC FAR
	; ��࠭塞 ���祭�� ���, �����塞�� ॣ���஢ � �����
	                        PUSH   SI
	                        PUSH   AX
	                        PUSH   BX
	                        PUSH   CX
	                        PUSH   DX
	                        PUSH   ES
	                        PUSH   DS
	                        PUSH   BP

	                        PUSH   CS
	                        POP    DS

	                        MOV    AX, 40h                                                                                  	; ᥣ����,��� �࠭���� 䫠�� ���ﭨ�� ����������, ���� �����
	                        MOV    ES, AX
	                        IN     AL, 60h                                                                                  	; �����뢠�� � AL ᪠�-��� ����⮩ ������
		
	                        MOV    AH, ES:[17h]                                                                             	; 䫠�� ����������
	                        AND    AH, 00001111b
	; �� �� ����� ctrl?
	                        CMP    AH, 00000100b
	                        JNE    TEST_FX
	; ����� �� ������ U ?
	                        IN     AL, 60h
	                        CMP    AL, 16h
	                        JNE    TEST_FX
	; ���㧪� �� ����⨨ ctrl+u
	                        MOV    AH, 0FFh
	                        MOV    AL, 01h
	                        INT    2Fh
	; �����蠥� ��ࠡ��� ������
			
	                        IN     AL, 61h                                                                                  	;����஫��� ���ﭨ� ����������
	                        OR     AL, 10000000b                                                                            	;����⨬, �� ������� ������
	                        OUT    61h, AL
	                        AND    AL, 01111111b                                                                            	;����⨬, �� ������� ����⨫�
	                        OUT    61h, AL
	                        MOV    AL, 20h
	                        OUT    20h, AL                                                                                  	;��ࠢ�� � ����஫��� ���뢠��� �ਧ��� ���� ���뢠���
			
	; ��室��
	                        JMP    QUIT
		
		
		
	TEST_FX:                
	                        SUB    AL, 58                                                                                   	; � AL ⥯��� ����� �㭪樮���쭮� ������
	F_3:                    
	                        CMP    AL, 3
	                        JNE    F_4
	                        NOT    IF_PRINT_SIGN
	                        CALL   CHANGE_FX
	                        JMP    REPLACE_TRANSLATE
	F_4:                    
	                        CMP    AL, 4
	                        JNE    F_5
	                        NOT    IF_CURSIVE
	                        CALL   CHANGE_FX
	                        CALL   SET_CURSIVE
	                        JMP    REPLACE_TRANSLATE
	F_5:                    
	                        CMP    AL, 5
	                        JNE    F_6
	                        NOT    IF_TRANSLATE
	                        CALL   CHANGE_FX
	                        JMP    REPLACE_TRANSLATE
	F_6:                    
	                        CMP    AL, 6
	                        JNE    REPLACE_TRANSLATE
	                        NOT    REPLACE_ENABLED
	                        CALL   CHANGE_FX
	                        JMP    REPLACE_TRANSLATE
				
	;������ ᨬ����
	REPLACE_TRANSLATE:      
		
	                        PUSHF
	                        CALL   DWORD PTR CS:[SAVEINT9_OFF]                                                              	; ��뢠�� �⠭����� ��ࠡ��稪 ���뢠���
	                        MOV    AX, 40h                                                                                  	; ᥣ����,��� �࠭���� 䫠�� ���ﭨ�� ����������, ���� �����
	                        MOV    ES, AX
	                        MOV    BX, ES:[1Ch]                                                                             	; ���� 墮��
	                        DEC    BX                                                                                       	; ᬥ�⨬�� ����� � ��᫥�����
	                        DEC    BX                                                                                       	; ����񭭮�� ᨬ����
	                        CMP    BX, 1Eh                                                                                  	; �� ��諨 �� �� �� �।��� ����?
	                        JAE    GO
	                        MOV    BX, 3Ch                                                                                  	; 墮�� ��襫 �� �।��� ����, ����� ��᫥���� ������ ᨬ���
	; ��室����	� ���� ����

	GO:                     
	                        MOV    DX, ES:[BX]                                                                              	; � DX 0 ������ ᨬ���
	;����祭 �� ०�� ������ ����� (�� ����� �㪢�)?
	                        CMP    REPLACE_ENABLED, TRUE
	                        JNE    IF_CHECK_TRANSLATE
		
	; ��, ����祭
	                        MOV    SI, 0
	                        MOV    CX, REPLACE_LENGTH                                                                       	;���-�� ������㥬�� ᨬ�����
		
	; �஢��塞, ��������� �� ⥪�騩 ᨬ��� � ᯨ᪥ ��� ��ॢ���
	CHECK_REPLACE:          
	                        CMP    DL,WHAT_REPLACE[SI]
	                        JE     BLOCK
	                        INC    SI
	                        LOOP   CHECK_REPLACE
	                        JMP    IF_CHECK_TRANSLATE
		
	; ������㥬
	BLOCK:                  
	                        MOV    ES:[BX], AX
	                        XOR    AX, AX
	                        MOV    AL, REPLACE_WITH[SI]
	                        MOV    ES:[BX], AX                                                                              	; ������ ᨬ����
	                        JMP    QUIT
	
	IF_CHECK_TRANSLATE:     
	; ����祭 �� ०�� ��ॢ���?
	                        CMP    IF_TRANSLATE, TRUE
	                        JNE    QUIT
		
	; ��, ����祭
	                        MOV    SI, 0
	                        MOV    CX, TRANSLATE_LENGTH                                                                     	; ���-�� ᨬ����� ��� ��ॢ���
	; �஢��塞, ��������� �� ⥪�騩 ᨬ��� � ᯨ᪥ ��� ��ॢ���
	IF_CHECK_TRANSLATE_LOOP:
	                        CMP    DL, WHAT_TRANSLATE[SI]
	                        JE     TRANSLATE
	                        INC    SI
	                        LOOP   IF_CHECK_TRANSLATE_LOOP
	                        JMP    QUIT
		
	; ��ॢ����
	TRANSLATE:              
	                        XOR    AX, AX
	                        MOV    AL, TO_TRANSLATE[SI]
	                        MOV    ES:[BX], AX                                                                              	; ������ ᨬ����
			
	QUIT:                   
	; ����⠭�������� �� ॣ�����
	                        POP    BP
	                        POP    DS
	                        POP    ES
	                        POP    DX
	                        POP    CX
	                        POP    BX
	                        POP    AX
	                        POP    SI
	                        IRET
NEWINT9 ENDP

	; ��ࠡ��稪 ���뢠��� int 1Ch ��뢠���� ����� 55 ��
NEWINT1Ch PROC FAR
	                        PUSH   AX
	                        PUSH   CS
	                        POP    DS
	
	                        PUSHF
	                        CALL   DWORD PTR CS:[SAVEINT1C_OFF]
	
	                        CMP    IF_PRINT_SIGN, TRUE                                                                      	; �᫨ ����� �ࠢ����� ������ (� ������ ��砥 F*)
	                        JNE    NOT_TO_PRINT
	
	                        CMP    COUNTER, PRINT_DELAY*1000/55 + 1                                                         	; ���-�� "⠪⮢"
	                        JE     PRINTER
		
	                        JMP    NOT_PRINT
		
	PRINTER:                
	                        NOT    IF_PRINT_SIGN
	                        MOV    COUNTER, 0
	                        CALL   PRINT_SIGNATURE
		
	NOT_PRINT:              
	                        ADD    COUNTER, 1
		
	NOT_TO_PRINT:           
	
	                        POP    AX
	
	                        IRET
NEWINT1Ch ENDP

	; ��ࠡ��稪 ���뢠��� 2Fh
	; ��㦨� ���:
	;  1) �஢�ન 䠪� ������⢨� TSR � ����� (�� AH=0FFh, AL=0)
	;     �㤥� ������� AH='A' � ��砥, �᫨ TSR 㦥 ����㦥�
	;  2) ���㧪� TSR �� ����� (�� AH=0FFh, AL=1)
NEWINT2Fh PROC
	                        CMP    AH, 0FFh                                                                                 	;�஢�ઠ - ��� �㭪��?
	                        JNE    OLD_2Fh                                                                                  	;��� - ���室 �� ���� ��ࠡ��稪
	                        CMP    AL, 0                                                                                    	;����㭪�� �஢�ન, ����㦥� �� १����� � ������
	                        JE     ALREADY_INSTALLED_2Fh
	                        CMP    AL, 1                                                                                    	;����㭪�� ���㧪� �� �����
	                        JE     UNINSTALL
	                        JMP    OLD_2Fh                                                                                  	;��� - �� ���� ��ࠡ��稪
	
	OLD_2Fh:                
	                        JMP    DWORD PTR CS:[SAVEINT2F_OFF]                                                             	;�맮� ��ண� ��ࠡ��稪�
	
	ALREADY_INSTALLED_2Fh:  
	                        MOV    AH, 'A'                                                                                  	;���� 'A', �᫨ १����� ����㦥�	� ������
	                        IRET
	
	UNINSTALL:              
	                        PUSH   DS
	                        PUSH   ES
	                        PUSH   DX
	                        PUSH   BX
	
	                        XOR    BX, BX
	
	; CS = ES, ��� ����㯠 � ��६����
	                        PUSH   CS
	                        POP    ES
	
	                        MOV    AX, 2509h
	                        MOV    DX, ES:SAVEINT9_OFF                                                                      	; �����頥� ���� ���뢠���
	                        MOV    DS, ES:SAVEINT9_SEGM
	                        INT    21h
	
	                        MOV    AX, 251Ch
	                        MOV    DX, ES:SAVEINT1C_OFF
	                        MOV    DS, ES:SAVEINT1C_SEGM
	                        INT    21h

	                        MOV    AX, 252Fh
	                        MOV    DX, ES:SAVEINT2F_OFF
	                        MOV    DS, ES:SAVEINT2F_SEGM
	                        INT    21h

	                        MOV    ES, CS:2Ch                                                                               	; ����㧨� � ES ���� ���㦥���
	                        MOV    AH, 49h                                                                                  	; ���㧨� �� ����� ���㦥���
	                        INT    21h
	                        JC     NOT_REMOVE
	
	                        PUSH   CS
	                        POP    ES                                                                                       	;� ES - ���� १����⭮� �ணࠬ��
	                        MOV    AH, 49h                                                                                  	;���㧨� �� ����� १�����
	                        INT    21h
	                        JC     NOT_REMOVE
	                        JMP    UNLOADED
	
	NOT_REMOVE:             
	; �뢮� ᮮ�饭�� � ��㤠筮� ���㧪�
	                        MOV    AH, 03h                                                                                  	; ����砥� ������ �����
	                        INT    10h
	                        LEA    BP, MSG_NOT_REMOVED
	                        MOV    CX, MSG_NOT_REMOVED_LEN
	                        MOV    BL, 0111b
	                        MOV    AX, 1301h
	                        INT    10h
	                        JMP    EXIT_2Fh
	
	UNLOADED:               
	; �뢮� ᮮ�饭�� �� 㤠筮� ���㧪�
	                        MOV    AH, 03h                                                                                  	; ����砥� ������ �����
	                        INT    10h
	                        LEA    BP, MSG_REMOVED
	                        MOV    CX, MSG_REMOVED_LENGTH
	                        MOV    BL, 0111b
	                        MOV    AX, 1301h
	                        INT    10h
	
	EXIT_2Fh:               
	                        POP    BX
	                        POP    DX
	                        POP    ES
	                        POP    DS
	                        IRET
NEWINT2Fh ENDP

	; ��楤�� �뢮�� ������ (���, ��㯯�)
	; ����ࠨ������ ���祭�ﬨ ��६����� � ��砫� ��室����
PRINT_SIGNATURE PROC
	                        PUSH   AX
	                        PUSH   DX
	                        PUSH   CX
	                        PUSH   BX
	                        PUSH   ES
	                        PUSH   SP
	                        PUSH   BP
	                        PUSH   SI
	                        PUSH   DI

	                        XOR    AX, AX
	                        XOR    BX, BX
	                        XOR    DX, DX
	
	                        MOV    AH, 03h                                                                                  	;�⥭�� ⥪�饩 ����樨 �����
	                        INT    10h
	                        PUSH   DX                                                                                       	;����頥� ���ଠ�� � ��������� ����� � �⥪
	
	                        CMP    PRINT_POSITION, 0
	                        JE     PRINT_TOP
	
	                        CMP    PRINT_POSITION, 1
	                        JE     PRINT_CENTER
	
	                        CMP    PRINT_POSITION, 2
	                        JE     PRINT_BOTTOM
	
	PRINT_TOP:              
	                        MOV    DH, 0
	                        MOV    DL, 15
	                        JMP    ACTUAL_PRINT
	
	PRINT_CENTER:           
	                        MOV    DH, 9
	                        MOV    DL, 15
	                        JMP    ACTUAL_PRINT
		
	PRINT_BOTTOM:           
	                        MOV    DH, 19
	                        MOV    DL, 15
	                        JMP    ACTUAL_PRINT
		
	ACTUAL_PRINT:           
	                        MOV    AH, 0Fh                                                                                  	;�⥭�� ⥪�饣� �����०���. � BH - ⥪��� ��࠭��
	                        INT    10h

	                        PUSH   CS
	                        POP    ES
		
	;�뢮� ����a ⠡����
	                        PUSH   DX
	                        LEA    BP, TABLE_TOP                                                                            	;����頥� � BP 㪠��⥫� �� �뢮����� ��ப�
	                        MOV    CX, TABLE_TOP_LENGTH                                                                     	;� CX - ����� ��ப�
	                        MOV    BL, 0111b                                                                                	;梥� �뢮������ ⥪�� (http://en.wikipedia.org/wiki/BIOS_color_attributes)
	                        MOV    AX, 1301h                                                                                	;AH=13h - ����� �-��, AL=01h - ����� ��६�頥��� �� �뢮�� ������� �� ᨬ����� ��ப�
	                        INT    10h
	                        POP    DX
	                        INC    DH
		
		
	;�뢮� ��ࢮ� �����
	                        PUSH   DX
	                        LEA    BP, LINE_1
	                        MOV    CX, LINE_1_LENGTH
	                        MOV    BL, 0111b
	                        MOV    AX, 1301h
	                        int    10h
	                        POP    DX
	                        INC    DH
		
	;�뢮� ��ன �����
	                        PUSH   DX
	                        LEA    BP, LINE_2
	                        MOV    CX, LINE_2_LENGTH
	                        MOV    BL, 0111b
	                        MOV    AX, 1301h
	                        INT    10h
	                        POP    DX
	                        INC    DH
		
	;�뢮� ���쥩 �����
	                        PUSH   DX
	                        LEA    BP, LINE_3
	                        MOV    CX, LINE_3_LENGTH
	                        MOV    BL, 0111b
	                        MOV    AX, 1301h
	                        INT    10h
	                        POP    DX
	                        INC    DH
		
	;�뢮� '����' ⠡����
	                        PUSH   DX
	                        LEA    BP, TABLE_BOTTOM
	                        MOV    CX, TABLE_BOTTOM_LENGTH
	                        MOV    BL, 0111b
	                        MOV    AX, 1301h
	                        INT    10h
	                        POP    DX
	                        INC    DH
		
	                        XOR    BX, BX
	                        POP    DX                                                                                       	;����⠭�������� �� �⥪� �०��� ��������� �����
	                        MOV    AH, 02h                                                                                  	;���塞 ��������� ����� �� ��ࢮ��砫쭮�
	                        INT    10h
	                        CALL   CHANGE_FX                                                                                	; ���塞 ��������
		
	                        POP    DI
	                        POP    SI
	                        POP    BP
	                        POP    SP
	                        POP    ES
	                        POP    BX
	                        POP    CX
	                        POP    DX
	                        POP    AX
	
	                        RET
PRINT_SIGNATURE ENDP

	; �㭪��, ����� � ����ᨬ��� �� 䫠�� IF_CURSIVE ����� ����⠭�� ᨬ���� � ���ᨢ� �� ���筮� � ������
	; ���� ᬥ�� �ந�室�� � ��楤�� CHANGE_FONT, � ����� �����⠢�������� �����
SET_CURSIVE PROC
	                        PUSH   ES                                                                                       	; ��࠭塞 ॣ�����
	                        PUSH   AX
	                        PUSH   CS
	                        POP    ES

	                        CMP    IF_CURSIVE, TRUE
	                        JNE    RESTORE_SYMBOL
	; �᫨ 䫠� ࠢ�� TRUE, �믮��塞 ������ ᨬ���� �� ���ᨢ�� ��ਠ��,
	; �।���⥫쭮 ��࠭�� ���� ᨬ��� � SAVED_SYMBOL
	
	                        CALL   SAVE_FONT
	                        MOV    CL, CHAR_CURSIVE
	SHIFT_TABLE:            
	; �� ����砥� � BP ⠡���� ��� ᨬ�����. ���� 㪠�뢠�� �� ᨬ��� 0
	; ���⮬� �㦭� ᮢ����� ᤢ�� 16*X - ��� X - ��� ᨬ����
	                        ADD    BP, 16
	                        LOOP   SHIFT_TABLE
	
	; �p� savefont ᬥ頥��� p�����p ES
	; ���⮬y �p�室���� ������ ⠪�� ��娭�樨, �⮡�
	; ������� ���y祭�� ������� � SAVED_SYMBOL
	; swap(ES, DS) � ��࠭���� ��ண� ���祭�� DS
	                        PUSH   DS
	                        POP    AX
	                        PUSH   ES
	                        POP    DS
	                        PUSH   AX
	                        POP    ES
	                        PUSH   AX

	                        MOV    SI, BP
	                        LEA    DI, SAVED_SYMBOL
	; ��p��塞 � ��p�����y� SAVED_SYMBOL ⠡���y �y����� ᨬ����
	                        MOV    CX, 16
	; MOVsb �� DS:SI � ES:DI
	                        REP    MOVSB
	; ��室�� ����樨 ᥣ���⮢ ����p�饭�
	                        POP    DS                                                                                       	; ����⠭������� DS

	; ������� ����ᠭ�� ᨬ���� �� �ypᨢ
	                        MOV    CX, 1
	                        MOV    DH, 0
	                        MOV    DL, CHAR_CURSIVE
	                        LEA    BP, CURSIVE_SYMBOL
	                        CALL   CHANGE_FONT
	                        JMP    EXIT_SET_CURSIVE
	
	RESTORE_SYMBOL:         
	; �᫨ 䫠� ࠢ�� 0, �믮��塞 ������ ���ᨢ���� ᨬ���� �� ���� ��ਠ��
	                        MOV    CX, 1
	                        MOV    DH, 0
	                        MOV    DL, CHAR_CURSIVE
	                        LEA    BP, SAVED_SYMBOL
	                        CALL   CHANGE_FONT
	
	EXIT_SET_CURSIVE:       
	                        POP    AX
	                        POP    ES
	                        RET
SET_CURSIVE ENDP
	
	; �㭪�� ᬥ�� ����⠭�� ᨬ���� (���ᨢ/��ଠ�쭮�)
	; �室�� �����:
	; DL = ����� ᨬ���� ��� ������
	; CX = ���-�� ᨬ����� �����塞�� ����ࠦ���� ᨬ�����
	; (��稭�� � ᨬ���� 㪠������� � DX)
	; ES:BP = ���� ⠡����
	;
	;  ���ᠭ�� ࠡ��� ��楤���:
	; �ந�室�� �맮� INT 10h (������ࢨ�) � �㭪樥� AH = 11h (�㭪樨 ������������)
	; ��ࠬ��� AL = 0 ᮮ�頥�, �� �㤥� �������� ����ࠦ���� ᨬ���� ��� ⥪�饣� ����
	; � �����, ����� AL = 1 ��� 2, �㤥� �������� ����ࠦ���� ⮫쪮 ��� ��।������� ���� (8x14 � 8x8 ᮮ⢥��⢥���)
	; ��ࠬ��� BH = 0Eh ᮮ�頥�, �� �� ��।����� ������� ����ࠦ���� ᨬ���� ��室���� �� 14 ����
	; (०�� 8x14 ��� ��� ࠧ 14 ����)
	; ��ࠬ��� BL = 0 - ���� ���� ��� ����㧪� (�� 0 �� 4)
	;
	;  १����:
	; ����ࠦ���� 㪠������� ᨬ���� �㤥� �������� �� �।�������� ���짮��⥫��.
	; ��������� �����࣭���� �� ᨬ����, ��室�騥�� �� ��࠭�

CHANGE_FONT PROC
	                        PUSH   AX
	                        PUSH   BX
	                        MOV    AX, 1100h
	                        MOV    BX, 1000h
	                        INT    10h
	                        POP    AX
	                        POP    BX
	                        RET
CHANGE_FONT ENDP

	; �㭪�� ��࠭���� ��ଠ�쭮�� ����⠭�� ᨬ����
	;  �室�� �����:
	; BH - ⨯ �����頥��� ᨬ���쭮� ⠡����
	;   0 - ⠡��� �� INT 1fh
	;   1 - ⠡��� �� INT 44h
	;   2-5 - ⠡��� �� 8x14, 8x8, 8x8 (top), 9x14
	;   6 - 8x16
	;
	; ���ᠭ�� ࠡ��� ��楤���
	; �ந�室�� �맮� INT 10h (������ࢨ�)
	; � �㭪樥� AH = 11h (�㭪樨 ������������)
	; ��ࠬ��� AL = 30 - ����㭪�� ����祭�� ���ଠ樨 � EGA
	;
	; १����:
	; � ES:BP ��室���� ⠡��� ᨬ����� (������)
	; � CX ��室���� ���� �� ᨬ���
	; � DL ������⢮ ��࠭��� ��ப
	; �����! �ந�室�� ᤢ�� ॣ���� ES ( ES �⠭������ ࠢ�� C000h )

SAVE_FONT PROC
	                        PUSH   AX
	                        PUSH   BX
	                        MOV    AX, 1130h
	                        MOV    BX, 0600h
	                        INT    10h
	                        POP    AX
	                        POP    BX
	                        RET
SAVE_FONT ENDP


	;��砫� �믮������ �᭮���� ��� �ணࠬ��
	INIT:                                                                                                                   	; ���� १�����
	                        MOV    AH, 03h
	                        INT    10h
	                        PUSH   DX
	                        MOV    AH,00h                                                                                   	; ��⠭���� �����०��� (83h  ⥪��  80x25  16/8  CGA,EGA  b800  Comp,RGB,Enhanced), ��� ���⪨ ��࠭�
	                        MOV    AL,83h
	                        INT    10h
	                        POP    DX
	                        MOV    AH, 02h
	                        INT    10h
	
	
	                        CALL   CL_CHECK_PARAMS
	                        MOV    AX,3509h                                                                                 	; ������� � ES:BX ����� 09
	                        INT    21h                                                                                      	; ���뢠���
	                                                                                  
	                        CMP    IF_NOT_UNLOAD_TSR, TRUE                                                                  	; �᫨ �뫠 �뢥���� �ࠢ��
	                        JE     EXIT_TMP                                                                                 	; ���� ��室��
	;�������� १����� �� �����
	;	CMP IF_UNLOAD_TSR, TRUE
	;	JE REMOVING_ON_PARAM
	;	JMP NOT_REMOVING_NOW
	REMOVING_ON_PARAM:      
	                        MOV    AH, 0FFh
	                        MOV    AL, 0
	                        INT    2Fh
	                        CMP    AH, 'A'                                                                                  	; �஢�ઠ ⮣�, ����㦥�� �� 㦥 �ணࠬ��
	                        JE     REMOVE
	 
	; NOT_REMOVING_NOW:
	                        JMP    TMP

	EXIT_TMP:               JMP    EXIT                                                                                     	; �㦭�, �⮡� �� �뫮 �訡�� ��-�� ���쭮�� ���室�

	TMP:                    
	                        PUSH   ES
	                        MOV    AX, DS:[2Ch]                                                                             	; psp
	                        MOV    ES, AX
	                        MOV    AH, 49h                                                                                  	; 墠�� �� ����� �⮡ ������� १����⮬?
	                        INT    21h
	                        POP    ES
	                        JC     NOT_ENOUGH_MEMORY                                                                        	; �� 墠⨫� - ��室��
	
	;��⠭�������� ���� ��ࠡ��稪�, ��࠭�� ����

	                        MOV    WORD PTR CS:SAVEINT9_OFF, BX
	                        MOV    WORD PTR CS:SAVEINT9_SEGM, ES
	                        MOV    AX, 2509h
	                        MOV    DX, OFFSET NEWINT9
	                        INT    21h
	
	                        MOV    AX,351Ch
	                        INT    21h
	                        MOV    WORD PTR CS:SAVEINT1C_OFF, BX
	                        MOV    WORD PTR CS:SAVEINT1C_SEGM, ES
	                        MOV    AX, 251Ch
	                        MOV    DX, OFFSET NEWINT1Ch
	                        INT    21h
	
	                        MOV    AX,352Fh
	                        INT    21h
	                        MOV    WORD PTR CS:SAVEINT2F_OFF, BX
	                        MOV    WORD PTR CS:SAVEINT2F_SEGM, ES
	                        MOV    AX, 252Fh
	                        MOV    DX, OFFSET NEWINT2Fh
	                        INT    21h

	                        CALL   CHANGE_FX
	                        MOV    DX, OFFSET MSG_INSTALLED                                                                 	; �뢮��� ᮮ�饭�� � ����㧪� १�����
	                        MOV    AH, 9
	                        INT    21h
	                        MOV    DX, OFFSET INIT                                                                          	; ��⠢��� � ����� १����⮬
	                        INT    27h
	; ����� �᭮���� �ணࠬ��
	REMOVE:                                                                                                                 	; ���㧪� �ணࠬ�� �� �����
	                        MOV    AH, 0FFh
	                        MOV    AL, 1
	                        INT    2Fh
	                        JMP    EXIT
	ALREADY_INSTALLED:      
	                        MOV    AH, 09h
	                        LEA    DX, MSG_INSTALLED_ALREADY
	                        INT    21h
	                        JMP    EXIT
	NOT_ENOUGH_MEMORY:                                                                                                      	; �� 墠⠥� �����, �⮡� ������� १����⮬
	                        MOV    DX, offset MSG_NE_MEM
	                        MOV    AH, 9
	                        INT    21h
	EXIT:                                                                                                                   	; ��室
	                        INT    20h

	; ��楤�� �஢�ન ��ࠬ��஢ ��
CL_CHECK_PARAMS PROC
	                        PUSH   CS
	                        POP    ES
	                        MOV    IF_NOT_UNLOAD_TSR, 0
	
	                        MOV    SI, 80h                                                                                  	;SI=ᬥ饭�� ��������� ��ப�.
	                        LODSB                                                                                           	;����稬 ���-�� ᨬ�����.
	                        OR     AL, AL                                                                                   	;�᫨ 0 ᨬ����� �������,
	                        JZ     EXIT_HELP                                                                                	;� �� � ���浪�.

	NEXT_CHAR:              
	
	                        INC    SI                                                                                       	;������ SI 㪠�뢠�� �� ���� ᨬ��� ��ப�.
	
	                        CMP    [SI], BYTE ptr 13
	                        JE     EXIT_HELP
	
	
	                        LODSW                                                                                           	;����砥� ��� ᨬ����
	                        CMP    AX, '?/'                                                                                 	;�� '/?' (����� �ᯮ������ � ���⭮� ���浪, �.�. AL:AH ����� AH:AL)
	                        JE     QUESTION
		
		
	                        JMP    EXIT_HELP
   
	QUESTION:               
	; �뢮� ��ப� �����
	                        MOV    AH,03
	                        int    10h
	                        LEA    BP, HELP
	                        MOV    CX, HELP_LENGTH
	                        MOV    BL, 0111b
	                        MOV    AX, 1301h
	                        int    10h
	; ����� �뢮�� ��ப� �����
	                        not    IF_NOT_UNLOAD_TSR                                                                        	;䫠� ⮣�, �� ����室��� �� ����㦠�� १�����
	                        JMP    NEXT_CHAR

	ERROR_PARAM:            
	;�뢮� ��ப�
	                        MOV    AH, 03h
	                        INT    10h
	                        LEA    BP, CS:ERROR_CL_MSG
	                        MOV    CX, ERROR_CL_MSG_LENGTH
	                        MOV    BL, 0111b
	                        MOV    AX, 1301h
	                        INT    10h
	;����� �뢮�� ��ப�
	EXIT_HELP:              
	                        RET
CL_CHECK_PARAMS ENDP

CODE ENDS
END START