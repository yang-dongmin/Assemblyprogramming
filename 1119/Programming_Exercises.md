# Review Question and Exercises

## Programming Exercises

* 아래 풀이는 모두 **32비트 모드(Irvine32)** 로 작성했습니다. `mWrite`, `mWriteln`, `mGotoxy` 등은 교재의 매크로 라이브러리(**Macros.inc**)를 사용합니다.




1. mReadkey 매크로 (mReadkey Macro)
* Create a macro that waits for a keystroke and returns the key that was pressed. The macro should include parameters for the ASCII code and keyboard scan code. Hint: Call ReadChar from the book's link library. Write a program that tests your macro. For example, the following code waits for a key; when it returns, the two arguments contain the ASCII code and scan code:
```assembly
.data
ascii BYTE ?
scan BYTE ?
.code
mReadkey ascii, scan

```
* **해석:** 키 입력을 기다렸다가 눌린 키를 반환하는 매크로를 만드세요. 매크로에는 ASCII 코드와 키보드 스캔 코드를 위한 매개변수가 있어야 합니다. (힌트: 책의 링크 라이브러리에 있는 ReadChar를 호출하세요.) 매크로를 테스트하는 프로그램도 작성하세요.
* Answer:
```assembly
INCLUDE Irvine32.inc
INCLUDE Macros.inc

;-----------------------------------------------------
mReadkey MACRO asciiVal:REQ, scanVal:REQ
;
; Waits for a keystroke.
; Returns: asciiVal = ASCII code, scanVal = scan code
;-----------------------------------------------------
    push  eax
    call  ReadChar              ; AL = ASCII 코드, AH = 스캔 코드
    mov   asciiVal,al
    mov   scanVal,ah
    pop   eax
ENDM

ESC_KEY = 1Bh

.data
ascii BYTE ?
scan  BYTE ?

.code
main PROC
    mWriteln "Press keys (ESC to quit)"
L1:
    mReadkey ascii, scan
    cmp   ascii,ESC_KEY             ; ESC 이면 종료
    je    Quit

    mWrite "ASCII = "
    movzx eax,ascii
    mov   ebx,TYPE ascii            ; 1바이트 단위로 출력
    call  WriteHexB
    mWrite "h   Scan = "
    movzx eax,scan
    call  WriteHexB
    mWriteln "h"
    jmp   L1
Quit:
    exit
main ENDP
END main

```


* **설명:** Irvine32의 `ReadChar` 는 키가 눌릴 때까지 기다린 뒤 **AL에 ASCII 코드, AH에 스캔 코드**를 반환합니다. 매크로는 이 두 값을 인자로 받은 변수에 저장하고, EAX는 push/pop으로 보존합니다. 문자 키가 아닌 키(방향키 등)는 ASCII 코드가 0입니다.
* **실행 결과 (a, A, 1 입력 예):**
```
Press keys (ESC to quit)
ASCII = 61h   Scan = 1Eh
ASCII = 41h   Scan = 1Eh
ASCII = 31h   Scan = 02h
```




2. mWritestringAttr 매크로 (mWritestringAttr Macro)
* (Requires reading ahead to Section 11.1.11.) Create a macro that writes a null-terminated string to the console with a given text color. The macro parameters should include the string name and the color. Hint: Call SetTextColor from the book's link library. Write a program that tests your macro with several strings in different colors. Sample call:
```assembly
.data
myString db "Here is my string",0
.code
mWritestring myString, white

```
* **해석:** (11.1.11절을 먼저 읽어야 합니다.) 널 종료 문자열을 지정한 글자 색으로 콘솔에 출력하는 매크로를 만드세요. 매크로 매개변수에는 문자열 이름과 색이 있어야 합니다. (힌트: 책의 링크 라이브러리에 있는 SetTextColor를 호출하세요.) 여러 문자열을 서로 다른 색으로 출력하여 매크로를 테스트하세요.
* Answer:
```assembly
INCLUDE Irvine32.inc

;-----------------------------------------------------
mWritestringAttr MACRO string:REQ, color:REQ
;
; Writes a null-terminated string in the given color,
; then restores the default color (light gray on black).
;-----------------------------------------------------
    push  eax
    push  edx
    mov   eax,color + (black * 16)      ; 글자색 + 배경색 * 16
    call  SetTextColor
    mov   edx,OFFSET string
    call  WriteString
    call  Crlf
    mov   eax,lightGray + (black * 16)  ; 기본 색으로 복원
    call  SetTextColor
    pop   edx
    pop   eax
ENDM

.data
myString BYTE "Here is my string",0
str1     BYTE "This line is yellow",0
str2     BYTE "This line is light green",0
str3     BYTE "This line is light red",0

.code
main PROC
    mWritestringAttr myString, white
    mWritestringAttr str1, yellow
    mWritestringAttr str2, lightGreen
    mWritestringAttr str3, lightRed
    exit
main ENDP
END main

```


* **설명:** `SetTextColor` 는 EAX의 하위 4비트를 글자색, 그다음 4비트를 배경색으로 사용하므로 `글자색 + 배경색 * 16` 을 넣습니다. `white`, `yellow`, `lightGreen` 등의 색 상수는 Irvine32.inc에 정의되어 있습니다. 출력 후 기본색(lightGray)으로 되돌려 다음 출력에 영향을 주지 않게 합니다.
* 문제의 호출 예에는 매크로 이름이 `mWritestring` 으로 적혀 있지만, 제목대로 `mWritestringAttr` 로 작성했습니다.
* **실행 결과:** 네 줄의 문자열이 각각 흰색, 노란색, 연두색, 연빨간색으로 출력됩니다.




3. mMove32 매크로 (mMove32 Macro)
* Write a macro named mMove32 that receives two 32-bit memory operands. The macro should move the source operand to the destination operand. Write a program that tests your macro.
* **해석:** 32비트 메모리 피연산자 두 개를 받는 mMove32 매크로를 작성하세요. 매크로는 source 피연산자를 destination 피연산자로 옮겨야 합니다. 매크로를 테스트하는 프로그램을 작성하세요.
* Answer:
```assembly
INCLUDE Irvine32.inc
INCLUDE Macros.inc

;-----------------------------------------------------
mMove32 MACRO destination:REQ, source:REQ
;
; Moves a 32-bit memory operand to another
; 32-bit memory operand. No registers are modified.
;-----------------------------------------------------
    push  source
    pop   destination
ENDM

.data
val1 DWORD 12345678h
val2 DWORD 0

.code
main PROC
    mMove32 val2, val1          ; val2 = val1

    mWrite "val1 = "
    mov   eax,val1
    call  WriteHex
    call  Crlf
    mWrite "val2 = "
    mov   eax,val2
    call  WriteHex
    call  Crlf
    exit
main ENDP
END main

```


* **설명:** x86에서는 `mov mem,mem` 이 불가능합니다. **스택을 거쳐** `push source` / `pop destination` 으로 옮기면 레지스터를 하나도 바꾸지 않고 메모리끼리 복사할 수 있습니다. (EAX를 쓰는 방법: `push eax` / `mov eax,source` / `mov destination,eax` / `pop eax`)
* **실행 결과:**
```
val1 = 12345678
val2 = 12345678
```




4. mMult32 매크로 (mMult32 Macro)
* Create a macro named mMult32 that multiplies two 32-bit memory operands and produces a 32-bit product. Write a program that tests your macro.
* **해석:** 32비트 메모리 피연산자 두 개를 곱하여 32비트 곱을 만드는 mMult32 매크로를 만드세요. 매크로를 테스트하는 프로그램을 작성하세요.
* Answer:
```assembly
INCLUDE Irvine32.inc
INCLUDE Macros.inc

;-----------------------------------------------------
mMult32 MACRO op1:REQ, op2:REQ, product:REQ
;
; product = op1 * op2 (32-bit unsigned product)
; EAX and EDX are preserved.
;-----------------------------------------------------
    push  eax
    push  edx
    mov   eax,op1
    mul   op2                   ; EDX:EAX = EAX * op2
    mov   product,eax           ; 하위 32비트만 저장
    pop   edx
    pop   eax
ENDM

.data
val1    DWORD 1000
val2    DWORD 2000
result  DWORD ?

.code
main PROC
    mMult32 val1, val2, result
    mWrite "1000 * 2000 = "
    mov   eax,result
    call  WriteDec
    call  Crlf
    exit
main ENDP
END main

```


* **설명:** `MUL` 은 32비트 피연산자를 곱해 64비트 결과를 **EDX:EAX** 에 저장하므로, 32비트 곱은 EAX만 저장합니다. MUL이 EDX를 덮어쓰므로 EAX와 함께 보존합니다. 결과가 32비트를 넘으면 CF = OF = 1이 되며 상위 비트는 버려집니다.
* **실행 결과:**
```
1000 * 2000 = 2000000
```




5. mReadInt 매크로 (mReadInt Macro)
* Create a macro named mReadInt that reads a 16- or 32-bit signed integer from standard input and returns the value in an argument. Use conditional operators to allow the macro to adapt to the size of the desired result. Write a program that tests the macro, passing it operands of various sizes.
* **해석:** 표준 입력에서 16비트 또는 32비트 부호 있는 정수를 읽어 인자로 반환하는 mReadInt 매크로를 만드세요. 조건부 연산자를 사용하여 결과의 크기에 맞게 매크로가 동작하도록 하세요. 여러 크기의 피연산자를 전달하여 매크로를 테스트하는 프로그램을 작성하세요.
* Answer:
```assembly
INCLUDE Irvine32.inc
INCLUDE Macros.inc

;-----------------------------------------------------
mReadInt MACRO intVal:REQ
;
; Reads a signed integer into a 16- or 32-bit variable.
;-----------------------------------------------------
    IF (TYPE intVal) EQ 2
        push  eax
        call  ReadInt           ; EAX = 입력한 정수
        mov   intVal,ax         ; 16비트 변수 → AX 저장
        pop   eax
    ELSEIF (TYPE intVal) EQ 4
        push  eax
        call  ReadInt
        mov   intVal,eax        ; 32비트 변수 → EAX 저장
        pop   eax
    ELSE
        ECHO Warning: mReadInt argument must be 16 or 32 bits
    ENDIF
ENDM

.data
wordVal  SWORD ?
dwordVal SDWORD ?

.code
main PROC
    mWrite "Enter a 16-bit integer: "
    mReadInt wordVal
    mWrite "Enter a 32-bit integer: "
    mReadInt dwordVal

    mWrite "wordVal  = "
    movsx eax,wordVal
    call  WriteInt
    call  Crlf
    mWrite "dwordVal = "
    mov   eax,dwordVal
    call  WriteInt
    call  Crlf
    exit
main ENDP
END main

```


* **설명:** `TYPE intVal` 은 어셈블 시에 알 수 있는 **상수(변수 크기)** 이므로 IF 식에 쓸 수 있습니다. 크기가 2이면 AX를, 4이면 EAX를 저장하는 코드가 **어셈블 시에 선택되어** 생성됩니다. 다른 크기를 넣으면 ECHO로 경고만 출력하고 코드는 생성되지 않습니다.
* **실행 결과 (−1234, 567890 입력 예):**
```
Enter a 16-bit integer: -1234
Enter a 32-bit integer: 567890
wordVal  = -1234
dwordVal = +567890
```




6. mWriteInt 매크로 (mWriteInt Macro)
* Create a macro named mWriteInt that writes a signed integer to standard output by calling the WriteInt library procedure. The argument passed to the macro can be a byte, word, or doubleword. Use conditional operators in the macro so it adapts to the size of the argument. Write a program that tests the macro, passing it arguments of different sizes.
* **해석:** WriteInt 라이브러리 프로시저를 호출하여 부호 있는 정수를 표준 출력에 쓰는 mWriteInt 매크로를 만드세요. 매크로에 전달되는 인자는 byte, word, doubleword가 될 수 있습니다. 조건부 연산자를 사용하여 인자 크기에 맞게 동작하도록 하세요. 여러 크기의 인자로 매크로를 테스트하는 프로그램을 작성하세요.
* Answer:
```assembly
INCLUDE Irvine32.inc
INCLUDE Macros.inc

;-----------------------------------------------------
mWriteInt MACRO intVal:REQ
;
; Writes a signed 8-, 16-, or 32-bit integer.
;-----------------------------------------------------
    IF ((TYPE intVal) NE 1) AND ((TYPE intVal) NE 2) AND ((TYPE intVal) NE 4)
        ECHO Warning: mWriteInt argument must be 8, 16, or 32 bits
        EXITM
    ENDIF
    push  eax
    IF (TYPE intVal) EQ 4
        mov   eax,intVal        ; doubleword → 그대로
    ELSE
        movsx eax,intVal        ; byte, word → 부호 확장
    ENDIF
    call  WriteInt
    pop   eax
ENDM

.data
byteVal  SBYTE  -5
wordVal  SWORD  -1000
dwordVal SDWORD 123456

.code
main PROC
    mWrite "byte  : "
    mWriteInt byteVal
    call  Crlf
    mWrite "word  : "
    mWriteInt wordVal
    call  Crlf
    mWrite "dword : "
    mWriteInt dwordVal
    call  Crlf
    exit
main ENDP
END main

```


* **설명:** WriteInt는 EAX의 32비트 부호 있는 값을 출력하므로, byte와 word는 **MOVSX로 부호를 유지한 채 32비트로 확장**해야 합니다 (MOVZX를 쓰면 −5가 251로 출력됨). 크기가 잘못된 인자는 먼저 검사하여 EXITM으로 빠져나갑니다.
* **실행 결과:**
```
byte  : -5
word  : -1000
dword : +123456
```




7. 교수의 잃어버린 휴대폰 (The Professor's Lost Phone)
* When the professor took the drunkard's walk around campus in Section 10.1.6, we discovered that he lost his cell phone somewhere along the path. When you simulate the drunken walk, your program must drop the phone wherever the professor is standing at some random time interval. Each time you run the program, the cell phone will be lost at a different time interval (and location).
* **해석:** 10.1.6절에서 교수가 캠퍼스를 술 취한 채 걸었을 때, 경로 어딘가에서 휴대폰을 잃어버렸다는 사실을 알게 되었습니다. 술 취한 걸음을 시뮬레이션할 때, 무작위 시점에 교수가 서 있는 위치에 휴대폰을 떨어뜨려야 합니다. 프로그램을 실행할 때마다 휴대폰은 다른 시점(과 위치)에 떨어져야 합니다.
* Answer:
```assembly
; Drunkard's Walk with a Lost Phone
INCLUDE Irvine32.inc
INCLUDE Macros.inc

WalkMax = 50
StartX = 25
StartY = 25

DrunkardWalk STRUCT
    path      COORD WalkMax DUP(<0,0>)
    pathsUsed WORD 0
    phoneStep WORD 0                    ; 휴대폰을 떨어뜨린 걸음 번호
    phoneLoc  COORD <0,0>               ; 휴대폰을 떨어뜨린 위치
DrunkardWalk ENDS

DisplayPosition PROTO currX:WORD, currY:WORD

.data
aWalk DrunkardWalk <>

.code
main PROC
    call  Randomize                     ; 실행할 때마다 다른 결과
    mov   esi,OFFSET aWalk
    call  TakeDrunkenWalk

    call  Crlf
    mWrite "The phone was lost at step "
    movzx eax,aWalk.phoneStep
    call  WriteDec
    mWrite ", location ("
    movzx eax,aWalk.phoneLoc.X
    call  WriteDec
    mWrite ","
    movzx eax,aWalk.phoneLoc.Y
    call  WriteDec
    mWriteln ")"
    exit
main ENDP

;------------------------------------------------------
TakeDrunkenWalk PROC
    LOCAL currX:WORD, currY:WORD, dropStep:DWORD
;
; Takes a walk in random directions and drops the
; phone at a randomly chosen step.
; Receives: ESI points to a DrunkardWalk structure
;------------------------------------------------------
    pushad
    mov   eax,WalkMax                   ; 휴대폰을 떨어뜨릴 걸음 (0 ~ 49)
    call  RandomRange
    mov   dropStep,eax

    mov   edi,esi
    add   edi,OFFSET DrunkardWalk.path
    mov   ecx,WalkMax                   ; loop counter
    mov   currX,StartX
    mov   currY,StartY
Again:
    ; Insert current location in array.
    mov   ax,currX
    mov   (COORD PTR [edi]).X,ax
    mov   ax,currY
    mov   (COORD PTR [edi]).Y,ax
    INVOKE DisplayPosition, currX, currY

    ; 현재 걸음 번호 = WalkMax - ECX
    mov   eax,WalkMax
    sub   eax,ecx
    .IF eax == dropStep                 ; 휴대폰을 떨어뜨릴 시점인가?
        mov   (DrunkardWalk PTR [esi]).phoneStep,ax
        mov   ax,currX
        mov   (DrunkardWalk PTR [esi]).phoneLoc.X,ax
        mov   ax,currY
        mov   (DrunkardWalk PTR [esi]).phoneLoc.Y,ax
        mWriteln "    *** The professor dropped the phone here! ***"
    .ENDIF

    mov   eax,4                         ; choose a direction (0-3)
    call  RandomRange
    .IF eax == 0                        ; North
        dec currY
    .ELSEIF eax == 1                    ; South
        inc currY
    .ELSEIF eax == 2                    ; West
        dec currX
    .ELSE                               ; East
        inc currX
    .ENDIF
    add   edi,TYPE COORD                ; point to next COORD
    loop  Again

    mov   (DrunkardWalk PTR [esi]).pathsUsed, WalkMax
    popad
    ret
TakeDrunkenWalk ENDP

;------------------------------------------------------
DisplayPosition PROC currX:WORD, currY:WORD
; Display the current X and Y positions.
;------------------------------------------------------
.data
commaStr BYTE ",",0
.code
    pushad
    movzx eax,currX
    call  WriteDec
    mov   edx,OFFSET commaStr
    call  WriteString
    movzx eax,currY
    call  WriteDec
    call  Crlf
    popad
    ret
DisplayPosition ENDP
END main

```


* **설명:**
  * DrunkardWalk 구조체에 휴대폰을 떨어뜨린 걸음 번호(`phoneStep`)와 위치(`phoneLoc`, COORD)를 추가했습니다.
  * 걷기 전에 `RandomRange(50)` 으로 휴대폰을 떨어뜨릴 걸음(0 ~ 49)을 정해 두고, 매 걸음마다 현재 걸음 번호 `WalkMax − ECX` 와 비교합니다.
  * 같아지면 현재 위치를 구조체에 저장하고 메시지를 출력합니다. `Randomize` 를 호출하므로 실행할 때마다 시점과 위치가 달라집니다.
* **실행 결과 예 (무작위이므로 매번 다름):**
```
25,25
25,24
26,24
...
27,22
    *** The professor dropped the phone here! ***
...
The phone was lost at step 17, location (27,22)
```




8. 확률을 넣은 술 취한 걸음 (Drunkard's Walk with Probabilities)
* When testing the DrunkardWalk program, you may have noticed that the professor doesn't seem to wander very far from the starting point. This is no doubt caused by an equal probability of the professor moving in any direction. Modify the program so there is a 50% probability the professor will continue to walk in the same direction as he or she did when taking the previous step. There should be a 10% probability that he or she will reverse direction and a 20% probability that he or she will turn either right or left. Assign a default starting direction before the loop begins.
* **해석:** DrunkardWalk 프로그램을 테스트하면 교수가 출발점에서 그리 멀리 가지 못하는 것을 알 수 있습니다. 모든 방향으로 움직일 확률이 같기 때문입니다. 교수가 **50% 확률로 이전 걸음과 같은 방향**으로 계속 걷고, **10% 확률로 반대 방향**, **20% 확률로 오른쪽 또는 왼쪽**으로 돌도록 프로그램을 수정하세요. 루프를 시작하기 전에 기본 시작 방향을 정하세요.
* Answer:
```assembly
; Drunkard's Walk with Probabilities
INCLUDE Irvine32.inc

WalkMax = 50
StartX = 25
StartY = 25

; 방향 번호 (시계 방향 순서)
NORTH = 0
EAST  = 1
SOUTH = 2
WEST  = 3

DrunkardWalk STRUCT
    path      COORD WalkMax DUP(<0,0>)
    pathsUsed WORD 0
DrunkardWalk ENDS

DisplayPosition PROTO currX:WORD, currY:WORD

.data
aWalk DrunkardWalk <>

.code
main PROC
    call  Randomize
    mov   esi,OFFSET aWalk
    call  TakeDrunkenWalk
    exit
main ENDP

;------------------------------------------------------
TakeDrunkenWalk PROC
    LOCAL currX:WORD, currY:WORD, currDir:DWORD
;
; Walks with direction probabilities:
;   50% same, 10% reverse, 20% right, 20% left
; Receives: ESI points to a DrunkardWalk structure
;------------------------------------------------------
    pushad
    mov   edi,esi
    add   edi,OFFSET DrunkardWalk.path
    mov   ecx,WalkMax
    mov   currX,StartX
    mov   currY,StartY
    mov   currDir,NORTH                 ; 기본 시작 방향
Again:
    mov   ax,currX
    mov   (COORD PTR [edi]).X,ax
    mov   ax,currY
    mov   (COORD PTR [edi]).Y,ax
    INVOKE DisplayPosition, currX, currY

    ; 방향 결정: 0 ~ 9 중 하나
    mov   eax,10
    call  RandomRange
    .IF eax < 5                         ; 0 ~ 4 : 50% 같은 방향
        ; 방향 그대로
    .ELSEIF eax == 5                    ; 5     : 10% 반대 방향
        add   currDir,2
    .ELSEIF eax < 8                     ; 6 ~ 7 : 20% 오른쪽
        add   currDir,1
    .ELSE                               ; 8 ~ 9 : 20% 왼쪽
        add   currDir,3
    .ENDIF
    and   currDir,3                     ; currDir = currDir mod 4

    ; 결정된 방향으로 한 칸 이동
    mov   eax,currDir
    .IF eax == NORTH
        dec currY
    .ELSEIF eax == EAST
        inc currX
    .ELSEIF eax == SOUTH
        inc currY
    .ELSE                               ; WEST
        dec currX
    .ENDIF
    add   edi,TYPE COORD
    loop  Again

    mov   (DrunkardWalk PTR [esi]).pathsUsed, WalkMax
    popad
    ret
TakeDrunkenWalk ENDP

;------------------------------------------------------
DisplayPosition PROC currX:WORD, currY:WORD
;------------------------------------------------------
.data
commaStr BYTE ",",0
.code
    pushad
    movzx eax,currX
    call  WriteDec
    mov   edx,OFFSET commaStr
    call  WriteString
    movzx eax,currY
    call  WriteDec
    call  Crlf
    popad
    ret
DisplayPosition ENDP
END main

```


* **설명:** 방향을 **시계 방향 순서**(북 0 → 동 1 → 남 2 → 서 3)로 번호를 매기면 방향 전환을 덧셈과 `AND 3`(mod 4)으로 간단하게 처리할 수 있습니다.

| RandomRange(10) | 확률 | 동작 | 방향 변화 |
| --- | --- | --- | --- |
| 0 ~ 4 | 50% | 같은 방향 | +0 |
| 5 | 10% | 반대 방향 | +2 |
| 6 ~ 7 | 20% | 오른쪽으로 회전 | +1 |
| 8 ~ 9 | 20% | 왼쪽으로 회전 | +3 (= −1) |

* "20% probability … turn either right or left" 를 오른쪽 20%, 왼쪽 20%로 해석했습니다 (50 + 10 + 20 + 20 = 100%).
* 같은 방향으로 계속 걸을 확률이 높아져 원래 프로그램보다 **출발점에서 더 멀리** 이동합니다.
* **실행 결과 예 (무작위이므로 매번 다름):**
```
25,25
25,24
25,23
25,22
26,22
27,22
...
```




9. 여러 doubleword 시프트 (Shifting Multiple Doublewords)
* Create a macro that shifts an array of 32-bit integers a variable number of bits in either direction, using the SHRD and SHLD instructions. Write a test program that tests your macro by shifting the same array in both directions and displaying the resulting values. You can assume that the array is in little-endian order. Here is a sample macro declaration:
```assembly
mShiftDoublewords MACRO arrayName, direction, numberOfBits

Parameters:
   arrayName      Name of the array
   direction      Right (R) or Left (L)
   numberOfBits   Number of bit positions to shift

```
* **해석:** SHRD와 SHLD 명령어를 사용하여 32비트 정수 배열을 원하는 방향으로 원하는 비트 수만큼 시프트하는 매크로를 만드세요. 같은 배열을 양쪽 방향으로 시프트하고 결과를 출력하는 테스트 프로그램을 작성하세요. 배열은 리틀 엔디언 순서(array[0]이 가장 낮은 자리)라고 가정합니다.
* Answer:
```assembly
INCLUDE Irvine32.inc
INCLUDE Macros.inc

;-----------------------------------------------------
mShiftDoublewords MACRO arrayName:REQ, direction:REQ, numberOfBits:REQ
;
; Shifts a little-endian array of doublewords as one
; large integer. direction = R or L, numberOfBits = 1~31
;-----------------------------------------------------
    LOCAL L1, L2
    push  eax
    push  ecx
    push  esi
    mov   cl,numberOfBits

    IFIDNI <direction>,<R>
    ;---- Right: 낮은 원소부터, 위 원소의 비트를 받아옴 ----
        mov   esi,0
    L1: cmp   esi,(LENGTHOF arrayName - 1) * TYPE arrayName
        jae   L2
        mov   eax,arrayName[esi + 4]    ; 바로 위 원소
        shrd  arrayName[esi],eax,cl     ; 위 원소의 하위 비트 → 현재 원소의 상위 비트
        add   esi,4
        jmp   L1
    L2: shr   arrayName[esi],cl         ; 가장 높은 원소: 0 이 채워짐
    ELSE
      IFIDNI <direction>,<L>
    ;---- Left: 높은 원소부터, 아래 원소의 비트를 받아옴 ----
        mov   esi,(LENGTHOF arrayName - 1) * TYPE arrayName
    L1: cmp   esi,0
        je    L2
        mov   eax,arrayName[esi - 4]    ; 바로 아래 원소
        shld  arrayName[esi],eax,cl     ; 아래 원소의 상위 비트 → 현재 원소의 하위 비트
        sub   esi,4
        jmp   L1
    L2: shl   arrayName[esi],cl         ; 가장 낮은 원소: 0 이 채워짐
      ELSE
        ECHO Warning: direction must be R or L
      ENDIF
    ENDIF
    pop   esi
    pop   ecx
    pop   eax
ENDM

.data
array DWORD 11111111h, 22222222h, 33333333h    ; = 33333333 22222222 11111111h

.code
main PROC
    mWrite "Original    : "
    call  ShowArray
    mShiftDoublewords array, R, 4
    mWrite "Right 4 bits: "
    call  ShowArray
    mShiftDoublewords array, L, 4
    mWrite "Left  4 bits: "
    call  ShowArray
    exit
main ENDP

;-----------------------------------------------------
; ShowArray
; Displays the array from the highest doubleword to
; the lowest (as one large hexadecimal number).
;-----------------------------------------------------
ShowArray PROC USES eax ecx esi
    mov   ecx,LENGTHOF array
    mov   esi,(LENGTHOF array - 1) * TYPE array
L1: mov   eax,array[esi]
    call  WriteHex
    mov   al,' '
    call  WriteChar
    sub   esi,4
    loop  L1
    call  Crlf
    ret
ShowArray ENDP
END main

```


* **설명:**
  * 리틀 엔디언이므로 배열 전체는 `array[2] array[1] array[0]` 순서의 하나의 96비트 정수로 봅니다.
  * **오른쪽 시프트:** `SHRD dest,src,cl` 은 dest를 오른쪽으로 밀고, 비는 상위 비트를 **src의 하위 비트**로 채웁니다. 아래 원소부터 처리해야 위 원소가 아직 바뀌기 전의 값을 넘겨받을 수 있습니다. 마지막(가장 높은) 원소는 `SHR` 로 0을 채웁니다.
  * **왼쪽 시프트:** `SHLD dest,src,cl` 은 dest를 왼쪽으로 밀고, 비는 하위 비트를 **src의 상위 비트**로 채웁니다. 위 원소부터 처리하고, 가장 낮은 원소는 `SHL` 로 0을 채웁니다.
  * SHRD/SHLD의 source는 레지스터여야 하므로 이웃 원소를 EAX로 먼저 읽습니다. 시프트 횟수는 CL에 넣습니다.
  * `IFIDNI` 로 방향 인자를 대소문자 구분 없이 검사합니다. 매크로 안의 레이블은 `LOCAL` 로 선언해 여러 번 호출해도 충돌하지 않게 했습니다.
* **실행 결과:**
```
Original    : 33333333 22222222 11111111
Right 4 bits: 03333333 32222222 21111111
Left  4 bits: 33333333 22222222 11111110
```
* 오른쪽으로 밀 때 가장 낮은 4비트(`1h`)가 밖으로 빠져나갔기 때문에, 다시 왼쪽으로 밀면 그 자리가 0으로 채워집니다.




10. 3-피연산자 명령어 (Three-Operand Instructions)
* Some computer instruction sets permit arithmetic instructions with three operands. Such operations sometimes appear in simple virtual assemblers used to introduce students to the concept of assembly language or using intermediate language in compilers. In the following macros, assume EAX is reserved for macro operations and is not preserved. Other registers modified by the macro must be preserved. All parameters are signed memory doublewords. Write macros that simulate the following operations:
```assembly
a. add3 destination, source1, source2
b. sub3 destination, source1, source2   (destination = source1 - source2)
c. mul3 destination, source1, source2
d. div3 destination, source1, source2   (destination = source1 / source2)

```
* For example, the following macro calls implement the expression x = (w + y) * z:
```assembly
.data
temp DWORD ?
.code
add3 temp, w, y         ; temp = w + y
mul3 x, temp, z         ; x = temp * z

```
* Write a program that tests your macros by implementing four arithmetic expressions, each involving multiple operations.
* **해석:** 일부 명령어 집합은 피연산자가 3개인 산술 명령어를 허용합니다. 다음 매크로에서 EAX는 매크로 연산 전용으로 보존하지 않아도 되지만, 그 외에 매크로가 바꾸는 레지스터는 보존해야 합니다. 모든 매개변수는 부호 있는 메모리 doubleword입니다. 위 연산을 흉내 내는 매크로를 작성하고, 여러 연산이 섞인 산술식 4개를 구현하여 테스트하세요.
* Answer:
```assembly
INCLUDE Irvine32.inc
INCLUDE Macros.inc

;---- a. destination = source1 + source2 ----
add3 MACRO destination:REQ, source1:REQ, source2:REQ
    mov   eax,source1
    add   eax,source2
    mov   destination,eax
ENDM

;---- b. destination = source1 - source2 ----
sub3 MACRO destination:REQ, source1:REQ, source2:REQ
    mov   eax,source1
    sub   eax,source2
    mov   destination,eax
ENDM

;---- c. destination = source1 * source2 ----
mul3 MACRO destination:REQ, source1:REQ, source2:REQ
    mov   eax,source1
    imul  eax,source2           ; 2-피연산자 IMUL: EDX 를 바꾸지 않음
    mov   destination,eax
ENDM

;---- d. destination = source1 / source2 ----
div3 MACRO destination:REQ, source1:REQ, source2:REQ
    push  edx                   ; IDIV 가 EDX 를 바꾸므로 보존
    mov   eax,source1
    cdq                         ; EDX:EAX 로 부호 확장
    idiv  source2               ; EAX = 몫
    mov   destination,eax
    pop   edx
ENDM

.data
w     SDWORD 10
y     SDWORD 5
z     SDWORD 3
v     SDWORD 4
x     SDWORD ?
temp  SDWORD ?
temp2 SDWORD ?

.code
main PROC
    ; 1. x = (w + y) * z
    add3  temp, w, y
    mul3  x, temp, z
    mWrite "(w + y) * z       = "
    mov   eax,x
    call  WriteInt
    call  Crlf

    ; 2. x = (w - y) * (z + v)
    sub3  temp, w, y
    add3  temp2, z, v
    mul3  x, temp, temp2
    mWrite "(w - y) * (z + v) = "
    mov   eax,x
    call  WriteInt
    call  Crlf

    ; 3. x = (w * y) / z
    mul3  temp, w, y
    div3  x, temp, z
    mWrite "(w * y) / z       = "
    mov   eax,x
    call  WriteInt
    call  Crlf

    ; 4. x = (w + y + z) / (v - y)
    add3  temp, w, y
    add3  temp, temp, z
    sub3  temp2, v, y
    div3  x, temp, temp2
    mWrite "(w + y + z) / (v - y) = "
    mov   eax,x
    call  WriteInt
    call  Crlf
    exit
main ENDP
END main

```


* **설명:**
  * x86 명령어는 피연산자가 최대 2개이고 메모리끼리 연산할 수 없으므로, **EAX를 중간 저장소**로 사용해 `mov eax,src1` → 연산 → `mov dest,eax` 순서로 3-피연산자 연산을 흉내 냅니다.
  * mul3은 2-피연산자 `IMUL eax,src2` 를 사용해 EDX를 건드리지 않습니다. div3은 `CDQ` / `IDIV` 가 EDX를 바꾸므로 push/pop으로 보존합니다.
  * 테스트 값은 w = 10, y = 5, z = 3, v = 4입니다. 3번은 50 / 3의 몫 16, 4번은 18 / (−1) = −18 로 부호 있는 나눗셈을 확인합니다.
* **실행 결과:**
```
(w + y) * z       = +45
(w - y) * (z + v) = +35
(w * y) / z       = +16
(w + y + z) / (v - y) = -18
```
