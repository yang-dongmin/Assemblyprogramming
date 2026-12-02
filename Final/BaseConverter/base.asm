;-----------------------------------------------------------
; base.asm
; 진법 변환기 : 10진수 <-> 2진·8진·16진 (2 ~ 16진법)
; 환경 : Windows, Visual Studio, MASM (32비트), Irvine32 라이브러리
;
; 메뉴
;   1. 비트 패턴 보기  : 10진수 -> 2진수 (SHL + CF), 16진수 (ROL + AND)
;   2. N진법으로 변환  : 10진수 -> 2 ~ 16진법 (DIV + 재귀 호출)
;   3. N진수 -> 10진수 : 문자열 -> 정수 (LODSB + IMUL)
;   0. 종료
;
; ※ Irvine32 에는 WriteBin / WriteHex 가 있지만,
;    변환 원리를 직접 구현하기 위해 사용하지 않았다.
;-----------------------------------------------------------
INCLUDE Irvine32.inc

;------------------- 매크로 -------------------
; 문자열 하나 출력 (EDX 는 보존)
mPrint MACRO text
    push  edx
    mov   edx, OFFSET text
    call  WriteString
    pop   edx
ENDM

;------------------- 데이터 -------------------
.data
menuStr     BYTE 0dh, 0ah, "======== Base Converter ========", 0dh, 0ah
            BYTE " 1. Show bit pattern (binary / hex)", 0dh, 0ah
            BYTE " 2. Convert to base N (2 ~ 16)", 0dh, 0ah
            BYTE " 3. Base N string -> decimal", 0dh, 0ah
            BYTE " 0. Exit", 0dh, 0ah
            BYTE "Select: ", 0
promptNum   BYTE "Decimal number: ", 0
promptBase  BYTE "Base (2 ~ 16): ", 0
promptStr   BYTE "Base N number (ex: FF, 1010): ", 0
lblBin      BYTE "  Binary  : ", 0
lblHex      BYTE "  Hex     : ", 0
lblBase1    BYTE "  Base-", 0
lblBase2    BYTE " : ", 0
lblDec      BYTE "  Decimal : ", 0
msgBadIn    BYTE "  * Please enter a number.", 0dh, 0ah, 0
msgBadMenu  BYTE "  * Select 0 ~ 3.", 0dh, 0ah, 0
msgBadBase  BYTE "  * Base must be 2 ~ 16.", 0dh, 0ah, 0
msgBadDig   BYTE "  * Invalid digit for this base.", 0dh, 0ah, 0
msgOvf      BYTE "  * Out of 32-bit range (max 2147483647).", 0dh, 0ah, 0
msgBye      BYTE "Bye!", 0dh, 0ah, 0

digits      BYTE "0123456789ABCDEF"     ; 자릿값 -> 문자 변환 표
num         SDWORD ?                    ; 입력한 10진수
base        DWORD ?                     ; 진법 (2 ~ 16)
buf         BYTE 33 DUP(0)              ; N진수 문자열 (최대 32자 + 0)

;------------------- 코드 -------------------
.code
main PROC
MenuLoop:
    mPrint menuStr
    call  ReadInt                       ; EAX = 메뉴 번호
    jo    BadInput                      ; 숫자가 아니면 OF = 1

    cmp   eax, 0
    je    Quit
    cmp   eax, 1
    je    Opt1
    cmp   eax, 2
    je    Opt2
    cmp   eax, 3
    je    Opt3
    mPrint msgBadMenu
    jmp   MenuLoop

;---- 1. 비트 패턴 보기 ----
Opt1:
    mPrint promptNum
    call  ReadInt
    jo    BadInput
    mov   num, eax

    mPrint lblBin
    mov   eax, num
    call  PrintBin                      ; 2진수 32자리
    call  Crlf

    mPrint lblHex
    mov   eax, num
    call  PrintHex                      ; 16진수 8자리
    mov   al, 'h'
    call  WriteChar
    call  Crlf
    jmp   MenuLoop

;---- 2. N진법으로 변환 ----
Opt2:
    mPrint promptNum
    call  ReadInt
    jo    BadInput
    mov   num, eax
    call  ReadBase                      ; EAX = 진법, 잘못되면 0
    cmp   eax, 0
    je    MenuLoop

    mPrint lblBase1                     ; "  Base-8 : "
    call  WriteDec
    mPrint lblBase2

    mov   eax, num
    test  eax, eax                      ; 부호 확인 (SF)
    jns   Positive
    push  eax
    mov   al, '-'                       ; 음수면 '-' 출력 후
    call  WriteChar
    pop   eax
    neg   eax                           ; 절댓값으로 바꿈 (2의 보수)
Positive:
    push  base                          ; 매개변수 2 : 진법
    push  eax                           ; 매개변수 1 : 값
    call  ToBase                        ; ToBase(값, 진법)
    call  Crlf
    jmp   MenuLoop

;---- 3. N진수 -> 10진수 ----
Opt3:
    call  ReadBase
    cmp   eax, 0
    je    MenuLoop

    mPrint promptStr
    mov   edx, OFFSET buf
    mov   ecx, SIZEOF buf               ; 최대 32자 + 0
    call  ReadString

    mov   esi, OFFSET buf               ; ESI = 문자열 주소
    mov   ecx, base                     ; ECX = 진법
    call  ParseBase                     ; EAX = 값, EDX = 상태
    cmp   edx, 1
    je    BadDigit
    cmp   edx, 2
    je    Overflow

    mPrint lblDec
    call  WriteDec
    call  Crlf
    jmp   MenuLoop

BadDigit:
    mPrint msgBadDig
    jmp   MenuLoop
Overflow:
    mPrint msgOvf
    jmp   MenuLoop
BadInput:
    mPrint msgBadIn
    jmp   MenuLoop

Quit:
    mPrint msgBye
    exit
main ENDP

;-----------------------------------------------------------
PrintBin PROC USES eax ebx ecx
; EAX 값을 32비트 2진수로 출력한다 (4비트마다 공백).
; SHL 로 최상위 비트를 CF 로 밀어내고, CF 를 보고 '0' / '1' 출력
; Receives: EAX = 값
;-----------------------------------------------------------
    mov   ebx, eax                      ; EBX = 아직 출력하지 않은 비트들
    mov   ecx, 32                       ; ECX = 남은 비트 수
BinLoop:
    shl   ebx, 1                        ; 최상위 비트 -> CF
    mov   al, '0'                       ; MOV 는 플래그를 바꾸지 않음
    jnc   BinPrint                      ; CF = 0 -> '0'
    mov   al, '1'                       ; CF = 1 -> '1'
BinPrint:
    call  WriteChar
    dec   ecx
    jz    BinDone                       ; 32비트 모두 출력
    test  ecx, 3                        ; 남은 비트 수가 4의 배수이면
    jnz   BinLoop
    mov   al, ' '                       ; 4비트마다 공백
    call  WriteChar
    jmp   BinLoop
BinDone:
    ret
PrintBin ENDP

;-----------------------------------------------------------
PrintHex PROC USES eax ebx ecx
; EAX 값을 16진수 8자리로 출력한다.
; ROL 로 상위 4비트를 하위로 돌린 뒤 AND 0Fh 로 4비트만 꺼냄
; Receives: EAX = 값
;-----------------------------------------------------------
    mov   ebx, eax                      ; EBX = 회전시키는 값
    mov   ecx, 8                        ; 32비트 = 4비트 x 8자리
HexLoop:
    rol   ebx, 4                        ; 최상위 4비트 -> 최하위 4비트
    mov   eax, ebx
    and   eax, 0Fh                      ; 하위 4비트만 남김 (0 ~ 15)
    mov   al, digits[eax]               ; digits[EAX] -> 문자
    call  WriteChar
    loop  HexLoop                       ; ECX-- , 0 이 아니면 반복
    ret
PrintHex ENDP

;-----------------------------------------------------------
ToBase PROC
; 부호 없는 값을 N진법으로 출력한다 (재귀).
; 몫이 0이 아니면 몫을 먼저 출력하고, 마지막에 나머지를 출력
; -> 나머지가 거꾸로 나오는 문제를 스택이 해결
;
; Receives: [ebp+8]  = 값   (스택 매개변수)
;           [ebp+12] = 진법 (스택 매개변수)
; Local   : [ebp-4]  = 나머지
;-----------------------------------------------------------
    push  ebp                           ; 이전 프레임의 EBP 저장
    mov   ebp, esp                      ; 새 프레임 시작
    sub   esp, 4                        ; 지역 변수 공간
    push  eax                           ; 사용할 레지스터 보존
    push  edx

    mov   eax, [ebp+8]                  ; EDX:EAX = 값
    mov   edx, 0                        ; 부호 없는 나눗셈 -> EDX = 0
    div   DWORD PTR [ebp+12]            ; EAX = 몫, EDX = 나머지
    mov   [ebp-4], edx                  ; 나머지 저장

    cmp   eax, 0                        ; 몫이 0이면 가장 앞자리
    je    PrintDigit
    push  DWORD PTR [ebp+12]            ; ToBase(몫, 진법) 재귀 호출
    push  eax
    call  ToBase
PrintDigit:
    mov   eax, [ebp-4]                  ; 이 단계의 나머지
    mov   al, digits[eax]               ; digits[나머지] -> 문자
    call  WriteChar

    pop   edx
    pop   eax
    mov   esp, ebp                      ; 지역 변수 제거
    pop   ebp
    ret   8                             ; 매개변수 8바이트 제거 (STDCALL)
ToBase ENDP

;-----------------------------------------------------------
ParseBase PROC USES ebx ecx esi
; N진수 문자열을 정수로 변환한다.
; 알고리즘 : 왼쪽 글자부터  값 = 값 x 진법 + 자릿값
; Receives: ESI = 문자열 주소, ECX = 진법
; Returns:  EAX = 값, EDX = 상태 (0 정상, 1 잘못된 문자, 2 오버플로)
;-----------------------------------------------------------
    mov   ebx, 0                        ; EBX = 결과 값
    cld                                 ; DF = 0 -> ESI 가 증가하는 방향
    cmp   BYTE PTR [esi], 0             ; 빈 문자열 (Enter 만 입력) 이면
    je    ParseBad                      ; 잘못된 입력으로 처리
ParseLoop:
    lodsb                               ; AL = [ESI], ESI++
    cmp   al, 0
    je    ParseOk                       ; 문자열 끝 (0)

    cmp   al, '0'
    jb    ParseBad
    cmp   al, '9'
    jbe   IsNum
    and   al, 11011111b                 ; 소문자 -> 대문자 (비트 5 끄기)
    cmp   al, 'A'
    jb    ParseBad
    cmp   al, 'F'
    ja    ParseBad
    sub   al, 'A' - 10                  ; 'A' ~ 'F' -> 10 ~ 15
    jmp   CheckDigit
IsNum:
    sub   al, '0'                       ; '0' ~ '9' -> 0 ~ 9
CheckDigit:
    movzx eax, al
    cmp   eax, ecx                      ; 자릿값 >= 진법 이면 잘못된 문자
    jae   ParseBad                      ; (예: 2진수에 '2')

    imul  ebx, ecx                      ; 값 = 값 x 진법
    jo    ParseOvf
    add   ebx, eax                      ; 값 = 값 + 자릿값
    jo    ParseOvf
    jmp   ParseLoop

ParseOk:
    mov   eax, ebx
    mov   edx, 0                        ; 상태 0 : 정상
    ret
ParseBad:
    mov   edx, 1                        ; 상태 1 : 잘못된 문자
    ret
ParseOvf:
    mov   edx, 2                        ; 상태 2 : 오버플로
    ret
ParseBase ENDP

;-----------------------------------------------------------
ReadBase PROC
; 진법을 입력받아 2 ~ 16 인지 검사한다.
; Returns: EAX = 진법 (잘못된 입력이면 0), base 변수에도 저장
;-----------------------------------------------------------
    mPrint promptBase
    call  ReadInt
    jo    BadBase                       ; 숫자가 아님
    cmp   eax, 2
    jl    BadBase                       ; 2 보다 작음
    cmp   eax, 16
    jg    BadBase                       ; 16 보다 큼
    mov   base, eax
    ret
BadBase:
    mPrint msgBadBase
    mov   eax, 0                        ; 0 반환 = 실패
    ret
ReadBase ENDP

END main
