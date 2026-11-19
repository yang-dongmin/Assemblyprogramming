# Review Question and Exercises

## Algorithm Workbench

1. 두 개의 필드를 가진 SampleStruct 구조체를 만드세요. field1은 16비트 WORD 하나, field2는 32비트 DWORD 20개의 배열입니다. 필드의 초기값은 정의하지 않아도 됩니다.
* Create a structure named SampleStruct containing two fields: field1, a single 16-bit WORD, and field2, an array of 20 32-bit DWORDs. The initial values of the fields may be left undefined.
* Answer:
```assembly
SampleStruct STRUCT
    field1 WORD ?
    field2 DWORD 20 DUP(?)
SampleStruct ENDS

```


* **설명:** 크기는 2 + 20 × 4 = 82바이트입니다. 성능을 위해 field2를 DWORD 경계에 맞추려면 field1 다음에 `ALIGN DWORD` 를 넣을 수 있습니다 (이때 크기는 84바이트).




2. SYSTEMTIME 구조체의 wHour 필드를 가져오는 문장을 작성하세요.
* Write a statement that retrieves the wHour field of a SYSTEMTIME structure.
* Answer:
```assembly
.data
sysTime SYSTEMTIME <>
.code
INVOKE GetLocalTime, ADDR sysTime
movzx eax,sysTime.wHour         ; wHour 는 WORD → EAX 로 0 확장

```


* **설명:** 16비트 레지스터로 바로 가져오려면 `mov ax,sysTime.wHour` 도 가능합니다.




3. 다음 Triangle 구조체를 사용하여 구조체 변수를 선언하고, 꼭짓점을 (0,0), (5,0), (7,6)으로 초기화하세요.
* Using the following Triangle structure, declare a structure variable and initialize its vertices to (0,0), (5,0), and (7,6):
```assembly
Triangle STRUCT
    Vertex1 COORD <>
    Vertex2 COORD <>
    Vertex3 COORD <>
Triangle ENDS

```
* Answer:
```assembly
.data
myTriangle Triangle < <0,0>, <5,0>, <7,6> >

```


* **설명:** 구조체 안의 구조체(COORD)도 꺾쇠괄호를 중첩해서 초기화합니다. `{ {0,0}, {5,0}, {7,6} }` 처럼 중괄호를 써도 됩니다.




4. Triangle 구조체의 배열을 선언하세요. 각 삼각형의 Vertex1을 (0...10, 0...10) 범위의 무작위 좌표로 초기화하는 루프를 작성하세요.
* Declare an array of Triangle structures. Write a loop that initializes Vertex1 of each triangle to random coordinates in the range (0...10, 0...10).
* Answer:
```assembly
NumTriangles = 10
.data
triangles Triangle NumTriangles DUP(<>)
.code
    call  Randomize                         ; 난수 시드 초기화
    mov   esi,0                             ; 배열 인덱스 (바이트 오프셋)
    mov   ecx,NumTriangles                  ; 루프 카운터
L1:
    mov   eax,11                            ; 0 ~ 10
    call  RandomRange
    mov   triangles[esi].Vertex1.X,ax
    mov   eax,11
    call  RandomRange
    mov   triangles[esi].Vertex1.Y,ax
    add   esi,TYPE Triangle                 ; 다음 삼각형 (12바이트)
    loop  L1

```


* **설명:** `RandomRange` 는 EAX = n을 받아 0 ~ n−1을 반환하므로 0 ~ 10을 얻으려면 11을 넣습니다. COORD의 X, Y는 WORD이므로 AX를 저장합니다. `TYPE Triangle` = COORD 3개 × 4바이트 = 12입니다.




5. 화면에 문자 하나를 출력하는 mPrintChar 매크로를 작성하세요. 매개변수는 두 개로, 첫 번째는 출력할 문자, 두 번째는 반복 횟수입니다.
* Write a macro named mPrintChar that displays a single character on the screen. It should have two parameters: the first specifies the character to be displayed and the second specifies how many times the character should be repeated. Here is a sample call:
```assembly
mPrintChar 'X',20

```
* Answer:
```assembly
mPrintChar MACRO char:REQ, count:REQ
    LOCAL L1
    push  eax
    push  ecx
    mov   al,char
    mov   ecx,count
L1: call  WriteChar
    loop  L1
    pop   ecx
    pop   eax
ENDM

```


* **설명:** 매크로 안의 레이블 L1은 여러 번 호출해도 충돌하지 않도록 `LOCAL` 로 선언합니다. count가 0이면 LOOP가 ECX를 0 → FFFFFFFFh로 줄여 매우 많이 반복하므로, 0이 들어올 수 있다면 `jecxz` 로 먼저 검사해야 합니다.




6. 0부터 n − 1 사이의 무작위 정수를 생성하는 mGenRandom 매크로를 작성하세요. n이 유일한 매개변수입니다.
* Write a macro named mGenRandom that generates a random integer between 0 and n − 1. Let n be the only parameter.
* Answer:
```assembly
mGenRandom MACRO n:REQ
    mov   eax,n
    call  RandomRange           ; EAX = 0 ~ n-1
ENDM

```


* **설명:** 결과는 EAX에 반환됩니다. 사용 예: `mGenRandom 100` → EAX = 0 ~ 99. 프로그램 시작 시 `call Randomize` 를 한 번 해야 실행할 때마다 다른 값이 나옵니다.




7. 안내 문구를 출력하고 사용자에게 정수를 입력받는 mPromptInteger 매크로를 작성하세요. 문자열 리터럴과 doubleword 변수 이름을 전달합니다.
* Write a macro named mPromptInteger that displays a prompt and inputs an integer from the user. Pass it a string literal and the name of a doubleword variable. Sample call:
```assembly
.data
minVal DWORD ?
.code
mPromptInteger "Enter the minimum value", minVal

```
* Answer:
```assembly
mPromptInteger MACRO prompt:REQ, returnVal:REQ
    push  eax
    mWrite prompt               ; 안내 문구 출력 (Macros.inc)
    call  ReadInt               ; EAX = 입력한 정수
    mov   returnVal,eax
    pop   eax
ENDM

```


* **설명:** 책의 `mWrite` 매크로를 중첩 호출하여 문자열 리터럴을 출력합니다. `ReadInt` 가 EAX를 덮어쓰므로 push/pop으로 보존합니다.




8. 커서 위치를 옮기고 문자열 리터럴을 콘솔 창에 출력하는 mWriteAt 매크로를 작성하세요. (힌트: 책의 매크로 라이브러리에 있는 mGotoxy와 mWrite를 호출하세요.)
* Write a macro named mWriteAt that locates the cursor and writes a string literal to the console window. Suggestion: Invoke the mGotoxy and mWrite macros from the book's macro library.
* Answer:
```assembly
mWriteAt MACRO X:REQ, Y:REQ, literal:REQ
    mGotoxy X,Y
    mWrite literal
ENDM

```


* **설명:** 사용 예: `mWriteAt 15,10,"Hi there"` → 10행 15열에 "Hi there" 출력. (10.2.3절 Debugging Macros의 예제와 같은 매크로)




9. 10.2.5절의 mWriteString 매크로를 호출하는 다음 문장이 확장된 코드를 보이세요.
* Show the expanded code produced by the following statement that invokes the mWriteString macro from Section 10.2.5:
```assembly
mWriteStr namePrompt

```
* Answer:
```assembly
push  edx
mov   edx,OFFSET namePrompt
call  WriteString
pop   edx

```


* **설명:** 문제에는 `mWriteStr` 로 적혀 있지만 Macros.inc의 매크로 이름은 `mWriteString` 입니다 (교재의 이전 판 이름).




10. 10.2.5절의 mReadString 매크로를 호출하는 다음 문장이 확장된 코드를 보이세요.
* Show the expanded code produced by the following statement that invokes the mReadString macro from Section 10.2.5:
```assembly
mReadStr customerName

```
* Answer:
```assembly
push  ecx
push  edx
mov   edx,OFFSET customerName
mov   ecx,SIZEOF customerName
call  ReadString
pop   edx
pop   ecx

```


* **설명:** ReadString은 EDX = 버퍼 주소, ECX = 최대 문자 수를 받습니다. mReadString은 `SIZEOF` 로 버퍼 크기를 자동으로 계산합니다. (9번과 마찬가지로 실제 이름은 `mReadString`)




11. 변수 이름 하나를 매개변수로 받는 mDumpMemx 매크로를 작성하세요. 이 매크로는 책의 라이브러리에 있는 mDumpMem 매크로를 호출하면서 변수의 오프셋, 단위 개수, 단위 크기를 전달해야 합니다. mDumpMemx 호출 예도 보이세요.
* Write a macro named mDumpMemx that receives a single parameter, the name of a variable. Your macro must call the mDumpMem macro from the book's library, passing it the variable's offset, number of units, and unit size. Demonstrate a call to the mDumpMemx macro.
* Answer:
```assembly
mDumpMemx MACRO varName:REQ
    mDumpMem OFFSET varName, LENGTHOF varName, TYPE varName
ENDM

.data
array DWORD 1,2,3,4,5,6,7,8
.code
mDumpMemx array             ; = mDumpMem OFFSET array, 8, 4

```




12. 기본 인자 초기값을 가진 매크로 매개변수의 예를 보이세요.
* Show an example of a macro parameter having a default argument initializer.
* Answer:
```assembly
mWriteln MACRO text:=<" ">
    mWrite text
    call  Crlf
ENDM

.code
mWriteln "Hello"            ; Hello 출력 후 줄바꿈
mWriteln                    ; 인자 없음 → " " 출력 후 줄바꿈

```




13. IF, ELSE, ENDIF 지시어를 사용하는 짧은 예를 작성하세요.
* Write a short example that uses the IF, ELSE, and ENDIF directives.
* Answer:
```assembly
DEBUG = 1                   ; 0 으로 바꾸면 다른 코드가 생성됨

.code
IF DEBUG EQ 1
    mWrite "Debug mode"
ELSE
    mWrite "Release mode"
ENDIF

```


* **설명:** IF는 어셈블 시에 평가되므로, DEBUG 값에 따라 둘 중 **한쪽의 코드만** 실행 파일에 들어갑니다.




14. IF 지시어를 사용하여 상수 매크로 매개변수 Z의 값을 검사하는 문장을 작성하세요. Z가 0보다 작으면 어셈블 중에 Z가 잘못되었다는 메시지를 표시합니다.
* Write a statement using the IF directive that checks the value of the constant macro parameter Z; if Z is less than zero, display a message during assembly indicating that Z is invalid.
* Answer:
```assembly
IF Z LT 0
    ECHO Warning: Z is invalid (Z < 0)
ENDIF

```




15. 매크로 매개변수가 문자열 리터럴 안에 들어 있을 때 & 연산자를 사용하는 짧은 매크로를 작성하세요.
* Write a short macro that demonstrates the use of the & operator when the macro parameter is embedded in a literal string.
* Answer:
```assembly
mShowVarName MACRO varName
    LOCAL msg
    .data
    msg BYTE "Variable: &varName",0
    .code
    push  edx
    mov   edx,OFFSET msg
    call  WriteString
    pop   edx
ENDM

.code
mShowVarName count          ; "Variable: count" 출력

```


* **설명:** `&` 가 없으면 문자열 안의 `varName` 이 그냥 글자로 남아 "Variable: varName" 이 출력됩니다.




16. 다음 mLocate 매크로 정의가 있다고 가정합니다. 각 문장으로 매크로가 확장될 때 전처리기가 생성하는 소스 코드를 보이세요.
* Assume the following mLocate macro definition. Show the source code generated by the preprocessor when the macro is expanded by each of the following statements:
```assembly
mLocate MACRO xval,yval
    IF xval LT 0            ;; xval < 0?
        EXITM               ;; if so, exit
    ENDIF
    IF yval LT 0            ;; yval < 0?
        EXITM               ;; if so, exit
    ENDIF
    mov  bx,0               ;; video page 0
    mov  ah,2               ;; locate cursor
    mov  dh,yval
    mov  dl,xval
    int  10h                ;; call the BIOS
ENDM

```
```assembly
.data
row BYTE 15
col BYTE 60
.code
mLocate -2,20
mLocate 10,20
mLocate col,row

```
* Answer:
```assembly
mLocate -2,20
                            ; xval(-2) < 0 → EXITM, 코드가 생성되지 않음

mLocate 10,20
    mov  bx,0
    mov  ah,2
    mov  dh,20
    mov  dl,10
    int  10h

mLocate col,row
    mov  bx,0
    mov  ah,2
    mov  dh,row
    mov  dl,col
    int  10h

```


* **설명:**
  * `mLocate -2,20` : 첫 번째 IF에서 −2 < 0이 참이므로 EXITM으로 매크로를 빠져나가 **아무 코드도 생성되지 않습니다**.
  * `mLocate 10,20` : 두 조건이 모두 거짓이므로 인자가 그대로 치환된 코드가 생성됩니다.
  * `mLocate col,row` : 교재가 의도한 답은 변수 이름이 그대로 치환된 위 코드입니다. 다만 IF 식에는 **변수 이름을 쓸 수 없으므로**(10.3.4절) 실제 MASM에서는 `IF col LT 0` 에서 상수가 필요하다는 오류가 날 수 있습니다. 변수 값은 실행 시에만 알 수 있기 때문입니다.
  * `;;` 주석은 확장 결과에 나타나지 않습니다.
