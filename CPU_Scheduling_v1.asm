.MODEL SMALL
.STACK 100H

.DATA
    ;Messages
    
    MSG_TITLE   DB '=== CPU Scheduling Simulator ===', 13, 10, '$'
    MSG_OPT1    DB '1. FCFS (First Come First Served)', 13, 10, '$'
    MSG_OPT2    DB '2. SJF (Shortest Job First)', 13, 10, '$'
    MSG_CHOOSE  DB 'Choose Algorithm: $'
    
    MSG_PNUM     DB 13, 10, 13, 10, 'Enter number of processes (1-5): $'
    MSG_BURST   DB 13, 10, 'Enter Burst Time for P$'
    MSG_COLON   DB ': $'
    
    MSG_RES     DB 13, 10, 13, 10, '--- Results (FCFS) ---', 13, 10, '$'
    TBL_HEAD    DB 'Process   Burst   Waiting   Turnaround', 13, 10, '$'
    SPACE       DB '         $' ; Spaces for table formatting 

    ; --- 2.Variables & Arrays 
    
    N           DB ?          
    BURST       DB 5 DUP(0)
    WAIT        DB 5 DUP(0)   
    TAT         DB 5 DUP(0)  

.CODE
MAIN PROC FAR
    
    .STARTUP        ;MOV AX, @DATA   MOV DS,AX
    

    ; --- Print Menu ---
    
    LEA DX, MSG_TITLE
    CALL PRINT_TEXT
    
    LEA DX, MSG_OPT1
    CALL PRINT_TEXT
    
    LEA DX, MSG_OPT2
    CALL PRINT_TEXT
    
    LEA DX, MSG_CHOOSE
    CALL PRINT_TEXT 
    

    ; Read user's algorithm choice (1 or 2)
    CALL READ_KEY   
    

   ; --- Read Number of Processes (N) ---  
   
    LEA DX, MSG_PNUM
    CALL PRINT_TEXT
    
    CALL READ_KEY
    
    SUB AL, 30H       ; Convert ASCII char to actual number
    MOV N, AL         ; Store number in variable N

    ; --- Loop to Read Burst Time for Each Process ---
    MOV CL, N         ; Set loop counter to N
    MOV CH, 0         ; Clear CH to ensure accurate CX loop count
    MOV SI, 0         ; Array index starts at 0

INPUT_LOOP:
    LEA DX, MSG_BURST
    CALL PRINT_TEXT
    
    ; Print process number (1, 2, 3...)
    MOV DX, SI
    INC DX            ; Increment because SI starts at 0 and we want P1
    ADD DL, 30H       ; Convert number to ASCII char for printing
    CALL PRINT_CHAR
    
    LEA DX, MSG_COLON
    CALL PRINT_TEXT

    ; Read Burst Time and store it in the array
    CALL READ_KEY
    SUB AL, 30H       ; Convert ASCII char to actual number
    MOV BURST[SI], AL ; Store value in BURST array at index SI
    
    INC SI            ; Move to next array index
    LOOP INPUT_LOOP   ; Repeat until CX reaches 0   
    
    
    

    ; --- FCFS Calculations ---  
    
    MOV WAIT[0], 0        ; First process always waits 0
    MOV AL, BURST[0]
    MOV TAT[0], AL        ; Turnaround time for first process = its Burst time

    MOV CL, N
    DEC CL                ; Calculate for remaining (N - 1) processes
    CMP CL, 0
    JE PRINT_STAGE        ; If only 1 process, jump directly to printing
    MOV CH, 0
    MOV SI, 1             ; Start calculations from second process (Index 1)

CALC_LOOP:
    ; Waiting Time: WAIT[SI] = WAIT[SI-1] + BURST[SI-1]
    MOV AL, WAIT[SI-1]
    ADD AL, BURST[SI-1]
    MOV WAIT[SI], AL

    ; Turnaround Time: TAT[SI] = WAIT[SI] + BURST[SI]
    ADD AL, BURST[SI]
    MOV TAT[SI], AL

    INC SI
    LOOP CALC_LOOP

    ; --- Print Results Table ---   
    
PRINT_STAGE:
    LEA DX, MSG_RES
    CALL PRINT_TEXT
    LEA DX, TBL_HEAD
    CALL PRINT_TEXT

    MOV CL, N
    MOV CH, 0
    MOV SI, 0

PRINT_LOOP:
    ; Print new line before each row
    MOV DL, 13
    CALL PRINT_CHAR
    MOV DL, 10
    CALL PRINT_CHAR

    ; 1. Print Process Name (e.g., P1)
    MOV DL, 'P'
    CALL PRINT_CHAR
    MOV DX, SI
    INC DX
    ADD DL, 30H
    CALL PRINT_CHAR
    LEA DX, SPACE
    CALL PRINT_TEXT

    ; 2. Print Burst Time
    MOV AL, BURST[SI]
    MOV AH, 0
    CALL PRINT_NUMBER
    LEA DX, SPACE
    CALL PRINT_TEXT

    ; 3. Print Waiting Time
    MOV AL, WAIT[SI]
    MOV AH, 0
    CALL PRINT_NUMBER
    LEA DX, SPACE
    CALL PRINT_TEXT

    ; 4. Print Turnaround Time
    MOV AL, TAT[SI]
    MOV AH, 0
    CALL PRINT_NUMBER

    INC SI
    LOOP PRINT_LOOP

    ; Exit program safely
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; ==========================================
; Helper Procedures
; ==========================================

PRINT_TEXT PROC       ; Print string pointed to by DX
    MOV AH, 09H
    INT 21H
    RET
PRINT_TEXT ENDP

PRINT_CHAR PROC       ; Print single character in DL
    MOV AH, 02H
    INT 21H
    RET
PRINT_CHAR ENDP

READ_KEY PROC         ; Read single key from keyboard into AL
    MOV AH, 01H
    INT 21H
    RET
READ_KEY ENDP

PRINT_NUMBER PROC     ; Print multi-digit number stored in AX
    PUSH BX           ; Save registers to preserve outer loop state
    PUSH CX
    PUSH DX

    MOV BX, 10
    MOV CX, 0
DIV_LOOP:
    MOV DX, 0
    DIV BX            ; Divide AX by 10 (quotient in AX, remainder in DX)
    PUSH DX           ; Push remainder digit onto stack
    INC CX            ; Count number of digits
    CMP AX, 0
    JNE DIV_LOOP
SHOW_LOOP:
    POP DX            ; Pop digits in reverse (correct) order
    ADD DL, 30H       ; Convert digit to ASCII
    MOV AH, 02H
    INT 21H
    LOOP SHOW_LOOP

    POP DX            ; Restore saved registers
    POP CX
    POP BX
    RET
PRINT_NUMBER ENDP

END MAIN