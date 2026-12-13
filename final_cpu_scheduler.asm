.MODEL SMALL
.STACK 100H

.DATA
    ; --- Messages ---
    MSG_TITLE   DB '======================================', 13, 10
                DB '      CPU Scheduling Simulator        ', 13, 10
                DB '======================================', 13, 10, '$'
    MSG_OPT1    DB '1. FCFS (First Come First Served)', 13, 10, '$'
    MSG_OPT2    DB '2. SJF  (Shortest Job First)', 13, 10, '$'
    MSG_CHOOSE  DB 'Choose Algorithm (1 or 2): $'
    
    MSG_PNUM    DB 13, 10, 13, 10, 'Enter number of processes (1-5): $'
    MSG_BURST   DB 13, 10, 'Enter Burst Time for P$'
    MSG_COLON   DB ': $'
    MSG_ERR     DB 13, 10,13,10, 'Invalid! Try again: $'
    
    MSG_RES1    DB 13, 10, 13, 10, '--- Results (FCFS) ---', 13, 10, '$'
    MSG_RES2    DB 13, 10, 13, 10, '--- Results (SJF) ---', 13, 10, '$'
    TBL_HEAD    DB 'Process   Burst   Waiting   Turnaround', 13, 10
                DB '--------------------------------------$'
    
    SPACE8      DB '        $'      ; 8 spaces (for 2-digit numbers)
    SPACE9      DB '         $'     ; 9 spaces (for 1-digit numbers)
    
    MSG_AVG_W   DB 13, 10, 13, 10, 'Average Waiting Time    : $'
    MSG_AVG_T   DB 13, 10, 'Average Turnaround Time : $'
    
    MSG_GANTT   DB 13, 10, 13, 10, 'Gantt Chart:', 13, 10, '$'
    G_BAR       DB '|  P$'
    G_END       DB '  $'
    G_PIPE      DB '|$'
    G_SP5       DB '     $'         ; 5 spaces (align 2-digit under |)
    G_SP6       DB '      $'        ; 6 spaces (align 1-digit under |)
    MSG_AGAIN   DB 13, 10, 13, 10, 'Run again? (Y/N): $'
    NEWLINE     DB 13, 10, '$'

    ; --- Variables & Arrays ---
    ALGO        DB ?              ; 1 for FCFS, 2 for SJF
    N           DB ?              ; Number of processes
    PID         DB 1, 2, 3, 4, 5  ; Process IDs
    BURST       DB 5 DUP(0)
    WAIT        DB 5 DUP(0)
    TAT         DB 5 DUP(0)
    SUM_W       DW 0
    SUM_T       DW 0
    TEMP_NUM    DW 0

.CODE
MAIN PROC FAR
    .STARTUP

START_APP:
    CALL RESET_VARS

    ; ---  Print Menu & Validate Choice ---
    LEA DX, MSG_TITLE
    CALL PRINT_TEXT
    LEA DX, MSG_OPT1
    CALL PRINT_TEXT
    LEA DX, MSG_OPT2
    CALL PRINT_TEXT
    LEA DX, MSG_CHOOSE
    CALL PRINT_TEXT

READ_ALGO:
    CALL READ_KEY
    CMP AL, '1'
    JE VALID_ALGO
    CMP AL, '2'
    JE VALID_ALGO
    LEA DX, MSG_ERR
    CALL PRINT_TEXT
    JMP READ_ALGO

VALID_ALGO:
    SUB AL, 30H
    MOV ALGO, AL

    ; --- Read & Validate Number of Processes (1-5) ---
    LEA DX, MSG_PNUM
    CALL PRINT_TEXT

READ_N:
    CALL READ_KEY
    CMP AL, '1'
    JB INVALID_N
    CMP AL, '5'
    JA INVALID_N
    JMP VALID_N

INVALID_N:
    LEA DX, MSG_ERR
    CALL PRINT_TEXT
    JMP READ_N

VALID_N:
    SUB AL, 30H
    MOV N, AL

    ; ---  Read Multi-Digit Burst Time (1-99) ---
    MOV CL, N
    MOV CH, 0
    MOV SI, 0

INPUT_LOOP:
    LEA DX, MSG_BURST
    CALL PRINT_TEXT
    
    MOV DX, SI
    INC DX
    ADD DL, 30H
    CALL PRINT_CHAR
    
    LEA DX, MSG_COLON
    CALL PRINT_TEXT

READ_BT:
    CALL READ_NUMBER
    CMP AX, 1
    JB INVALID_BT
    CMP AX, 99
    JA INVALID_BT
    MOV BURST[SI], AL
    JMP NEXT_INPUT

INVALID_BT:
    LEA DX, MSG_ERR
    CALL PRINT_TEXT
    JMP READ_BT

NEXT_INPUT:
    INC SI
    LOOP INPUT_LOOP  ;reading BT

    ; --- Sort if SJF (ALGO = 2) ---
    CMP ALGO, 2
    JNE CALC_STAGE
    CALL SORT_SJF

    ; --- Calculations ---
CALC_STAGE:
    MOV WAIT[0], 0
    MOV AL, BURST[0]
    MOV TAT[0], AL
    
    MOV AH, 0
    MOV SUM_T, AX
    MOV SUM_W, 0

    MOV CL, N
    DEC CL
    CMP CL, 0
    JE PRINT_STAGE
    MOV CH, 0
    MOV SI, 1

CALC_LOOP:
    MOV AL, WAIT[SI-1]
    ADD AL, BURST[SI-1]
    MOV WAIT[SI], AL
    MOV AH, 0
    ADD SUM_W, AX

    MOV AL, WAIT[SI]
    ADD AL, BURST[SI]
    MOV TAT[SI], AL
    MOV AH, 0
    ADD SUM_T, AX

    INC SI
    LOOP CALC_LOOP

    ; --- Print Aligned Results Table ---
PRINT_STAGE:
    CMP ALGO, 2
    JE HEADER_SJF
    LEA DX, MSG_RES1
    CALL PRINT_TEXT
    JMP SHOW_TBL

HEADER_SJF:
    LEA DX, MSG_RES2
    CALL PRINT_TEXT

SHOW_TBL:
    LEA DX, TBL_HEAD
    CALL PRINT_TEXT

    MOV CL, N
    MOV CH, 0
    MOV SI, 0

PRINT_LOOP:
    LEA DX, NEWLINE
    CALL PRINT_TEXT

    ; 1. Process Name (always 2 chars like P1 -> print 8 spaces)
    MOV DL, 'P'
    CALL PRINT_CHAR
    MOV DL, PID[SI]
    ADD DL, 30H
    CALL PRINT_CHAR
    LEA DX, SPACE8
    CALL PRINT_TEXT

    ; 2. Burst Time (aligned)
    MOV AL, BURST[SI]
    MOV AH, 0
    CALL PRINT_NUMBER
    MOV AL, BURST[SI]
    CALL ALIGN_COL

    ; 3. Waiting Time (aligned)
    MOV AL, WAIT[SI]
    MOV AH, 0
    CALL PRINT_NUMBER
    MOV AL, WAIT[SI]
    CALL ALIGN_COL

    ; 4. Turnaround Time
    MOV AL, TAT[SI]
    MOV AH, 0
    CALL PRINT_NUMBER

    INC SI
    LOOP PRINT_LOOP

    ; ---  Print Averages ---
    LEA DX, MSG_AVG_W
    CALL PRINT_TEXT
    MOV AX, SUM_W
    MOV BL, N
    DIV BL
    MOV AH, 0
    CALL PRINT_NUMBER

    LEA DX, MSG_AVG_T
    CALL PRINT_TEXT
    MOV AX, SUM_T
    MOV BL, N
    DIV BL
    MOV AH, 0
    CALL PRINT_NUMBER

    ; --- Draw Aligned Gantt Chart ---
    CALL DRAW_GANTT

    ; --- Ask to Run Again (Y/N) ---
    LEA DX, MSG_AGAIN
    CALL PRINT_TEXT
    CALL READ_KEY
    CMP AL, 'Y'
    JE DO_RESTART
    CMP AL, 'y'
    JE DO_RESTART
    JMP EXIT_APP

DO_RESTART:
    LEA DX, NEWLINE
    CALL PRINT_TEXT
    JMP START_APP

EXIT_APP:
    MOV AH, 4CH
    INT 21H
MAIN ENDP


; Helper Procedures


ALIGN_COL PROC            ; Print 8 spaces if AL >= 10, else 9 spaces
    CMP AL, 10
    JAE TWO_DIG_SP
    LEA DX, SPACE9
    CALL PRINT_TEXT
    RET
TWO_DIG_SP:
    LEA DX, SPACE8
    CALL PRINT_TEXT
    RET
ALIGN_COL ENDP

RESET_VARS PROC
    MOV SUM_W, 0
    MOV SUM_T, 0
    MOV CX, 5
    MOV SI, 0
    MOV AL, 1
RST_LOOP:
    MOV PID[SI], AL
    MOV BURST[SI], 0
    MOV WAIT[SI], 0
    MOV TAT[SI], 0
    INC AL
    INC SI
    LOOP RST_LOOP
    RET
RESET_VARS ENDP

READ_NUMBER PROC
    PUSH BX
    PUSH CX
    PUSH DX

    MOV TEMP_NUM, 0

READ_DIGIT:
    CALL READ_KEY
    CMP AL, 13
    JE DONE_READ

    CMP AL, '0'
    JB BAD_CHAR
    CMP AL, '9'
    JA BAD_CHAR

    SUB AL, 30H
    MOV AH, 0
    MOV CX, AX

    MOV AX, TEMP_NUM
    MOV BX, 10
    MUL BX
    ADD AX, CX
    MOV TEMP_NUM, AX
    JMP READ_DIGIT

BAD_CHAR:
    MOV TEMP_NUM, 0
DONE_READ:
    MOV AX, TEMP_NUM
    POP DX
    POP CX
    POP BX
    RET
READ_NUMBER ENDP

SORT_SJF PROC
    MOV CL, N
    DEC CL
    CMP CL, 0
    JLE SORT_END
    MOV CH, 0

OUTER_LOOP:
    PUSH CX
    MOV SI, 0
    MOV CL, N
    DEC CL

INNER_LOOP:
    MOV AL, BURST[SI]
    MOV BL, BURST[SI+1]
    CMP AL, BL
    JBE NO_SWAP

    MOV BURST[SI], BL
    MOV BURST[SI+1], AL

    MOV AL, PID[SI]
    MOV BL, PID[SI+1]
    MOV PID[SI], BL
    MOV PID[SI+1], AL

NO_SWAP:
    INC SI
    LOOP INNER_LOOP

    POP CX
    LOOP OUTER_LOOP

SORT_END:
    RET
SORT_SJF ENDP

DRAW_GANTT PROC
    LEA DX, MSG_GANTT
    CALL PRINT_TEXT

    MOV CL, N
    MOV CH, 0
    MOV SI, 0

GANTT_TOP:
    LEA DX, G_BAR
    CALL PRINT_TEXT
    MOV DL, PID[SI]
    ADD DL, 30H
    CALL PRINT_CHAR
    LEA DX, G_END
    CALL PRINT_TEXT
    INC SI
    LOOP GANTT_TOP

    LEA DX, G_PIPE
    CALL PRINT_TEXT
    LEA DX, NEWLINE
    CALL PRINT_TEXT

    MOV AX, 0
    CALL PRINT_NUMBER

    MOV CL, N
    MOV CH, 0
    MOV SI, 0

GANTT_TIME:
    MOV AL, TAT[SI]
    CMP AL, 10
    JAE G_TWO_DIG
    LEA DX, G_SP6
    CALL PRINT_TEXT
    JMP G_PRINT_T

G_TWO_DIG:
    LEA DX, G_SP5
    CALL PRINT_TEXT

G_PRINT_T:
    MOV AL, TAT[SI]
    MOV AH, 0
    CALL PRINT_NUMBER
    INC SI
    LOOP GANTT_TIME

    RET
DRAW_GANTT ENDP

PRINT_TEXT PROC
    MOV AH, 09H
    INT 21H
    RET
PRINT_TEXT ENDP

PRINT_CHAR PROC
    MOV AH, 02H
    INT 21H
    RET
PRINT_CHAR ENDP

READ_KEY PROC
    MOV AH, 01H
    INT 21H
    RET
READ_KEY ENDP

PRINT_NUMBER PROC
    PUSH BX
    PUSH CX
    PUSH DX

    MOV BX, 10
    MOV CX, 0
DIV_LOOP:
    MOV DX, 0
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE DIV_LOOP
SHOW_LOOP:
    POP DX
    ADD DL, 30H
    MOV AH, 02H
    INT 21H
    LOOP SHOW_LOOP

    POP DX
    POP CX
    POP BX
    RET
PRINT_NUMBER ENDP

END MAIN
