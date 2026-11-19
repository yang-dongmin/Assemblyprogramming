#-----------------------------------------------------------
# calc.s
# 정수 두 개를 입력받아 사칙연산 결과와
# AX, BX, CX, DX 레지스터의 내용을 출력하는 프로그램
# 환경 : macOS, x86-64 (Apple Silicon에서는 Rosetta 2로 실행)
# 문법 : Intel 문법 (.intel_syntax noprefix)
# 빌드 : clang -arch x86_64 calc.s -o calc
# 실행 : ./calc
#
# 레지스터 사용
#   AX : 첫 번째 수 → 연산 결과 (나눗셈은 몫)
#   BX : 두 번째 수
#   CX : 연산 번호 (1 = 덧셈, 2 = 뺄셈, 3 = 곱셈, 4 = 나눗셈)
#   DX : 곱셈 결과의 상위 16비트 / 나눗셈의 나머지
#-----------------------------------------------------------
    .intel_syntax noprefix

#------------------- 매크로 -------------------
# 연산 직후의 AX, BX, CX, DX 를 메모리에 저장
# (printf 를 호출하면 레지스터 값이 바뀌므로 먼저 저장해 둠)
.macro SAVE_REGS
    mov   word ptr [rip + regAX], ax
    mov   word ptr [rip + regBX], bx
    mov   word ptr [rip + regCX], cx
    mov   word ptr [rip + regDX], dx
.endm

# 저장된 레지스터 하나를 "AX=000Fh(15)" 형식으로 출력
.macro PRINT_REG name, var
    lea   rdi, [rip + fmtReg]
    lea   rsi, [rip + \name]
    movzx edx, word ptr [rip + \var]    # 16진수 출력용 (부호 없이 확장)
    movsx ecx, word ptr [rip + \var]    # 10진수 출력용 (부호 확장)
    xor   eax, eax
    call  _printf
.endm

#------------------- 문자열 상수 -------------------
    .section __TEXT,__cstring
promptA:  .asciz "첫 번째 정수 입력 (-32768 ~ 32767): "
promptB:  .asciz "두 번째 정수 입력 (-32768 ~ 32767): "
fmtIn:    .asciz "%hd"
fmtOp:    .asciz "\n[%s] %d %s %d = %d\n"
fmtDiv:   .asciz "\n[나눗셈] %d / %d = 몫 %d, 나머지 %d\n"
fmtReg:   .asciz "  %s=%04Xh(%d)"
newline:  .asciz "\n"
msgOvf:   .asciz "  ※ 16비트 범위를 넘어 오버플로가 발생했습니다.\n"
msgDiv0:  .asciz "\n[나눗셈] 0으로 나눌 수 없습니다.\n"
msgDivOv: .asciz "\n[나눗셈] -32768 / -1 은 몫이 16비트 범위를 넘어 계산할 수 없습니다.\n"
msgErr:   .asciz "정수를 입력해야 합니다.\n"

nameAdd:  .asciz "덧셈"
nameSub:  .asciz "뺄셈"
nameMul:  .asciz "곱셈"
symAdd:   .asciz "+"
symSub:   .asciz "-"
symMul:   .asciz "*"
nameAX:   .asciz "AX"
nameBX:   .asciz "BX"
nameCX:   .asciz "CX"
nameDX:   .asciz "DX"

#------------------- 데이터 -------------------
    .section __DATA,__data
    .p2align 1
numA:     .word 0                       # 첫 번째 수
numB:     .word 0                       # 두 번째 수
regAX:    .word 0                       # 저장된 레지스터 값
regBX:    .word 0
regCX:    .word 0
regDX:    .word 0
ovf:      .byte 0                       # 오버플로 플래그(OF) 저장

#------------------- 코드 -------------------
    .section __TEXT,__text
    .globl _main
_main:
    push  rbp                           # 스택 프레임 생성
    mov   rbp, rsp
    push  rbx                           # RBX 는 callee-saved → 보존
    sub   rsp, 8                        # RSP 16바이트 정렬

#---- 1. 두 수 입력 ----
    lea   rdi, [rip + promptA]
    xor   eax, eax
    call  _printf
    lea   rdi, [rip + fmtIn]            # scanf("%hd", &numA)
    lea   rsi, [rip + numA]
    xor   eax, eax
    call  _scanf
    cmp   eax, 1                        # 정수 1개를 읽었는지 확인
    jne   InputError

    lea   rdi, [rip + promptB]
    xor   eax, eax
    call  _printf
    lea   rdi, [rip + fmtIn]            # scanf("%hd", &numB)
    lea   rsi, [rip + numB]
    xor   eax, eax
    call  _scanf
    cmp   eax, 1
    jne   InputError

#---- 2. 덧셈 : AX = AX + BX ----
    mov   ax, word ptr [rip + numA]
    mov   bx, word ptr [rip + numB]
    mov   cx, 1                         # 연산 번호
    xor   dx, dx                        # 사용하지 않음 → 0
    add   ax, bx
    seto  byte ptr [rip + ovf]          # 오버플로 여부 저장
    SAVE_REGS

    lea   rdi, [rip + fmtOp]            # printf(fmtOp, "덧셈", a, "+", b, AX)
    lea   rsi, [rip + nameAdd]
    movsx edx, word ptr [rip + numA]
    lea   rcx, [rip + symAdd]
    movsx r8d, word ptr [rip + numB]
    movsx r9d, word ptr [rip + regAX]
    xor   eax, eax
    call  _printf
    call  PrintOverflow
    call  PrintRegs

#---- 3. 뺄셈 : AX = AX - BX ----
    mov   ax, word ptr [rip + numA]
    mov   bx, word ptr [rip + numB]
    mov   cx, 2
    xor   dx, dx
    sub   ax, bx
    seto  byte ptr [rip + ovf]
    SAVE_REGS

    lea   rdi, [rip + fmtOp]
    lea   rsi, [rip + nameSub]
    movsx edx, word ptr [rip + numA]
    lea   rcx, [rip + symSub]
    movsx r8d, word ptr [rip + numB]
    movsx r9d, word ptr [rip + regAX]
    xor   eax, eax
    call  _printf
    call  PrintOverflow
    call  PrintRegs

#---- 4. 곱셈 : DX:AX = AX * BX ----
    mov   ax, word ptr [rip + numA]
    mov   bx, word ptr [rip + numB]
    mov   cx, 3
    imul  bx                            # 부호 있는 곱셈, 32비트 결과
    SAVE_REGS

    movzx eax, word ptr [rip + regAX]   # 결과 = (DX << 16) | AX
    movsx r9d, word ptr [rip + regDX]
    shl   r9d, 16
    or    r9d, eax

    lea   rdi, [rip + fmtOp]
    lea   rsi, [rip + nameMul]
    movsx edx, word ptr [rip + numA]
    lea   rcx, [rip + symMul]
    movsx r8d, word ptr [rip + numB]
    xor   eax, eax
    call  _printf
    call  PrintRegs

#---- 5. 나눗셈 : AX = 몫, DX = 나머지 ----
    cmp   word ptr [rip + numB], 0      # 0으로 나누기 검사
    je    DivByZero
    cmp   word ptr [rip + numA], -32768 # -32768 / -1 검사 (몫 범위 초과)
    jne   DoDiv
    cmp   word ptr [rip + numB], -1
    je    DivOverflow
DoDiv:
    mov   ax, word ptr [rip + numA]
    mov   bx, word ptr [rip + numB]
    mov   cx, 4
    cwd                                 # AX 를 DX:AX 로 부호 확장
    idiv  bx                            # AX = 몫, DX = 나머지
    SAVE_REGS

    lea   rdi, [rip + fmtDiv]           # printf(fmtDiv, a, b, 몫, 나머지)
    movsx esi, word ptr [rip + numA]
    movsx edx, word ptr [rip + numB]
    movsx ecx, word ptr [rip + regAX]
    movsx r8d, word ptr [rip + regDX]
    xor   eax, eax
    call  _printf
    call  PrintRegs
    jmp   Done

DivByZero:
    lea   rdi, [rip + msgDiv0]
    xor   eax, eax
    call  _printf
    jmp   Done

DivOverflow:
    lea   rdi, [rip + msgDivOv]
    xor   eax, eax
    call  _printf
    jmp   Done

InputError:
    lea   rdi, [rip + msgErr]
    xor   eax, eax
    call  _printf
    mov   eax, 1                        # return 1
    jmp   Exit

Done:
    xor   eax, eax                      # return 0
Exit:
    add   rsp, 8
    pop   rbx
    pop   rbp
    ret

#-----------------------------------------------------------
# PrintRegs : 저장된 AX, BX, CX, DX 를 한 줄로 출력
#-----------------------------------------------------------
PrintRegs:
    push  rbp                           # RSP 16바이트 정렬
    mov   rbp, rsp
    PRINT_REG nameAX, regAX
    PRINT_REG nameBX, regBX
    PRINT_REG nameCX, regCX
    PRINT_REG nameDX, regDX
    lea   rdi, [rip + newline]
    xor   eax, eax
    call  _printf
    pop   rbp
    ret

#-----------------------------------------------------------
# PrintOverflow : 오버플로가 있었으면 안내 문구 출력
#-----------------------------------------------------------
PrintOverflow:
    cmp   byte ptr [rip + ovf], 0
    je    NoOvf
    push  rbp
    mov   rbp, rsp
    lea   rdi, [rip + msgOvf]
    xor   eax, eax
    call  _printf
    pop   rbp
NoOvf:
    ret
