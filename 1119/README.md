# 1119

## 10.1 구조체 (Structures)

### 1. 구조체 개요

**구조체(structure)** 는 논리적으로 관련된 변수 그룹에 붙인 **템플릿(패턴)** 임. 구조체 안의 변수를 **필드(field)** 라고 함.

* 프로그램 문장은 구조체를 **하나의 단위로** 다루거나, **개별 필드에** 접근할 수 있음.
* 구조체는 보통 **서로 다른 타입의 필드**를 포함함.
* **공용체(union)** 도 여러 식별자를 묶지만, 식별자들이 **같은 메모리 영역을 겹쳐서** 사용함.

#### COORD 구조체

Windows API에 정의된 **COORD** 구조체는 화면의 X, Y 좌표를 나타냄.

```assembly
COORD STRUCT
    X WORD ?            ; offset 00
    Y WORD ?            ; offset 02
COORD ENDS
```

```
COORD 메모리 배치 (4바이트)

offset:  00      02      04
         ┌───────┬───────┐
         │   X   │   Y   │
         │ WORD  │ WORD  │
         └───────┴───────┘
```

* 각 필드는 구조체 시작 위치로부터의 **오프셋**을 가짐 (X = 0, Y = 2).

---

### 2. 구조체 정의 (Defining Structures)

구조체는 **STRUCT** 와 **ENDS** 지시어로 정의함.

```assembly
name STRUCT
    field-declarations
name ENDS
```

#### 필드 초기값 (Field Initializers)

| 종류 | 설명 |
| --- | --- |
| **Undefined** | `?` 연산자 → 필드 내용을 정의하지 않음 |
| **String literals** | 따옴표로 둘러싼 문자열 |
| **Integers** | 정수 상수와 정수 식 |
| **Arrays** | `DUP` 연산자로 배열 원소 초기화 |

#### Example: Employee 구조체

```assembly
Employee STRUCT
    IdNum         BYTE "000000000"
    LastName      BYTE 30 DUP(0)
    Years         WORD 0
    SalaryHistory DWORD 0,0,0,0
Employee ENDS
```

슬라이드의 메모리 배치 그림:

```
┌─────────────┬──────────┬───┬─────┬─────┬─────┬─────┐
│ "000000000" │ (null)   │ 0 │  0  │  0  │  0  │  0  │
└─────────────┴──────────┴───┴─────┴─────┴─────┴─────┘
    IdNum       LastName   │  └──── SalaryHistory ────┘
   (9 bytes)   (30 bytes)  │         (4 × DWORD)
                         Years
                       (WORD)
```

* `IdNum` 은 문자열 `"000000000"` (9바이트), `LastName` 은 0으로 채운 30바이트(그림의 "null"), `Years` 는 0, `SalaryHistory` 는 4개의 DWORD 0으로 초기화됨.

---

### 3. 구조체 필드 정렬 (Aligning Structure Fields)

메모리 입출력 성능을 높이려면 구조체 멤버를 **데이터 타입에 맞는 주소로 정렬**해야 함. 그렇지 않으면 CPU가 멤버에 접근하는 데 **시간이 더 걸림**.

```assembly
ALIGN datatype
```

```assembly
Employee STRUCT
    IdNum         BYTE "000000000"      ;  9
    LastName      BYTE 30 DUP(0)        ; 30
    ALIGN         WORD                  ;  1 byte added
    Years         WORD 0                ;  2
    ALIGN         DWORD                 ;  2 bytes added
    SalaryHistory DWORD 0,0,0,0         ; 16
Employee ENDS                           ; 60 total
```

```
정렬된 Employee 의 오프셋 (총 60바이트)

offset  0          9                       39 40  42 44                  60
        ┌──────────┬────────────────────────┬─┬───┬──┬───────────────────┐
        │  IdNum   │       LastName         │P│Yrs│PP│   SalaryHistory   │
        │ 9 bytes  │       30 bytes         │1│ 2 │ 2│     16 bytes      │
        └──────────┴────────────────────────┴─┴───┴──┴───────────────────┘
                                             ↑       ↑
                              ALIGN WORD (패딩 1)   ALIGN DWORD (패딩 2)
```

* LastName이 끝나는 오프셋은 39(홀수) → `ALIGN WORD` 로 1바이트를 채워 **Years가 40(2의 배수)** 에서 시작.
* Years가 끝나는 오프셋은 42 → `ALIGN DWORD` 로 2바이트를 채워 **SalaryHistory가 44(4의 배수)** 에서 시작.
* 정렬하지 않으면 9 + 30 + 2 + 16 = **57바이트**, 정렬하면 패딩 3바이트가 추가되어 **60바이트**.

#### Table 10-1. Alignment of Structure Members

| 멤버 타입 | 정렬 |
| --- | --- |
| BYTE, SBYTE | 8비트(byte) 경계 |
| WORD, SWORD | 16비트(word) 경계 |
| DWORD, SDWORD | 32비트(doubleword) 경계 |
| QWORD | 64비트(quadword) 경계 |
| REAL4 | 32비트(doubleword) 경계 |
| REAL8 | 64비트(quadword) 경계 |
| structure | 멤버 중 **가장 큰 정렬 요구 사항** |
| union | **첫 번째 멤버**의 정렬 요구 사항 |

---

### 4. 구조체 변수 선언 (Declaring Structure Variables)

구조체 변수는 선언하면서 특정 값으로 초기화할 수 있음(선택).

```assembly
identifier structureType < initializer-list >
                           initializer [, initializer] . . .
```

* 빈 꺾쇠괄호 **`< >`** 를 쓰면 구조체 정의에 있는 **기본 필드 값**이 들어감.

```assembly
.data
point1 COORD <5,10>             ; X = 5,  Y = 10
point2 COORD <20>               ; X = 20, Y = ?
point3 COORD <>                 ; X = ?,  Y = ?
worker Employee <>              ; (default initializers)
```

**선택한 필드의 초기값만 재정의(override)** 할 수도 있음.

```assembly
person1 Employee <"555223333">          ; IdNum만 지정
person2 Employee {"555223333"}          ; 중괄호 { } 도 사용 가능
person3 Employee <,"dJones">            ; IdNum은 기본값, LastName만 지정
person4 Employee <,,,2 DUP(20000)>      ; SalaryHistory 앞 2개만 20000
```

| 변수 | IdNum | LastName | Years | SalaryHistory |
| --- | --- | --- | --- | --- |
| person1 | "555223333" | 기본값(0) | 0 | 0,0,0,0 |
| person2 | "555223333" | 기본값(0) | 0 | 0,0,0,0 |
| person3 | 기본값 | "dJones" | 0 | 0,0,0,0 |
| person4 | 기본값 | 기본값 | 0 | **20000,20000**,0,0 |

* 쉼표로 앞 필드를 건너뛰면 그 필드는 기본값을 유지함.

#### 구조체 배열 (Array of Structures)

```assembly
NumPoints = 3
AllPoints COORD NumPoints DUP(<0,0>)
```

#### 구조체 변수 정렬 (Aligning Structure Variables)

프로세서 성능을 위해 구조체 변수를 **가장 큰 구조체 멤버 크기의 경계**에 맞춰 정렬하는 것이 좋음.

```assembly
.data
ALIGN DWORD
person Employee <>
```

* Employee에서 가장 큰 멤버는 DWORD(SalaryHistory)이므로 DWORD 경계로 정렬함.

---

### 5. 구조체 변수 참조 (Referencing Structure Variables)

구조체 변수와 구조체 이름에 **TYPE** 과 **SIZEOF** 연산자를 사용할 수 있음.

```assembly
.data
worker Employee <>

TYPE Employee           ; 60
SIZEOF Employee         ; 60
SIZEOF worker           ; 60
```

#### 멤버 참조 (References to Members)

이름이 있는 구조체 멤버를 참조할 때는 **구조체 변수를 한정자(qualifier)로** 붙여야 함.

```assembly
TYPE Employee.SalaryHistory         ; 4
LENGTHOF Employee.SalaryHistory     ; 4
SIZEOF Employee.SalaryHistory       ; 16
TYPE Employee.Years                 ; 2
```

| 식 | 값 | 의미 |
| --- | --- | --- |
| `TYPE Employee.SalaryHistory` | 4 | 원소 하나(DWORD)의 크기 |
| `LENGTHOF Employee.SalaryHistory` | 4 | 원소 개수 |
| `SIZEOF Employee.SalaryHistory` | 16 | 전체 크기 (4 × 4) |
| `TYPE Employee.Years` | 2 | WORD |

```assembly
.data
worker Employee <>
.code
mov  dx,worker.Years
mov  worker.SalaryHistory,20000         ; first salary
mov  [worker.SalaryHistory+4],30000     ; second salary
```

* 배열 필드의 두 번째 원소는 `+4` (DWORD 크기)로 접근함.

#### OFFSET 연산자 사용

구조체 변수 안에 있는 **필드의 주소**를 OFFSET 연산자로 얻을 수 있음.

```assembly
mov  edx,OFFSET worker.LastName
```

---

### 6. 간접 및 인덱스 피연산자 (Indirect and Indexed Operands)

**간접 피연산자**를 쓰면 ESI 같은 레지스터로 구조체 멤버를 가리킬 수 있음. 구조체 주소를 **프로시저에 전달**하거나 **구조체 배열**을 다룰 때 유연함. 간접 피연산자를 참조할 때는 **PTR 연산자가 필요**함.

```assembly
mov  esi,OFFSET worker
mov  ax,(Employee PTR [esi]).Years
```

* `[esi]` 만으로는 어떤 구조체인지 알 수 없으므로 `Employee PTR` 로 타입을 알려 줘야 `.Years` 의 오프셋(40)을 계산할 수 있음.

#### 인덱스 피연산자 (Indexed Operands)

인덱스 피연산자로 **구조체 배열**에 접근할 수 있음.

```assembly
.data
department Employee 5 DUP(<>)
.code
mov  esi,TYPE Employee              ; index = 1
mov  department[esi].Years, 4
```

* ESI = `TYPE Employee` = 60 → 배열의 **두 번째 원소(인덱스 1)** 의 Years에 4를 저장함.

---

### 7. 배열 순회 (Looping through an Array)

간접 또는 인덱스 주소 지정과 루프를 함께 사용하여 구조체 배열을 처리할 수 있음.

```assembly
; Loop Through Array (AllPoints.asm)
INCLUDE Irvine32.inc
NumPoints = 3
.data
ALIGN WORD
AllPoints COORD NumPoints DUP(<0,0>)
.code
main PROC
    mov  edi,0                          ; array index
    mov  ecx,NumPoints                  ; loop counter
    mov  ax,1                           ; starting X, Y values
L1: mov  (COORD PTR AllPoints[edi]).X,ax
    mov  (COORD PTR AllPoints[edi]).Y,ax
    add  edi,TYPE COORD
    inc  ax
    loop L1
    exit
main ENDP
END main
```

| 반복 | EDI | AX | 저장 결과 |
| --- | --- | --- | --- |
| 1 | 0 | 1 | AllPoints[0] = (1, 1) |
| 2 | 4 | 2 | AllPoints[1] = (2, 2) |
| 3 | 8 | 3 | AllPoints[2] = (3, 3) |

* `TYPE COORD` = 4이므로 EDI가 4씩 증가하며 다음 원소로 이동함.

---

### 8. 정렬된 구조체 멤버의 성능 (Performance of Aligned Structure Members)

정렬하지 않은 `EmployeeBad` 와 정렬한 `Employee` 를 비교하는 실험.

```assembly
EmployeeBad STRUCT                      Employee STRUCT
    IdNum    BYTE "000000000"               IdNum    BYTE "000000000"
    LastName BYTE 30 DUP(0)                 LastName BYTE 30 DUP(0)
    Years    WORD 0                         ALIGN    WORD
    SalaryHistory DWORD 0,0,0,0             Years    WORD 0
EmployeeBad ENDS                            ALIGN    DWORD
                                            SalaryHistory DWORD 0,0,0,0
                                        Employee ENDS
```

```assembly
.data
ALIGN DWORD
startTime DWORD ?                       ; align startTime
emp Employee <>                         ; or: emp EmployeeBad <>
.code
    call GetMSeconds                    ; get starting time
    mov  startTime,eax
    mov  ecx,0FFFFFFFFh                 ; loop counter
L1: mov  emp.Years,5
    mov  emp.SalaryHistory,35000
    loop L1
    call GetMSeconds                    ; get starting time
    sub  eax,startTime
    call WriteDec                       ; display elapsed time
```

* 약 42억 번(0FFFFFFFFh) 반복하면서 Years와 SalaryHistory에 값을 저장하고, 걸린 시간(밀리초)을 출력함.
* `EmployeeBad` 는 Years(오프셋 39)와 SalaryHistory(오프셋 41)가 **정렬되지 않은 주소**에 있어 접근이 느림 → `Employee` 쪽이 **더 빠르게** 실행됨.

---

### 9. Example: 시스템 시간 출력 (Displaying the System Time)

```assembly
; Structures (ShowTime.ASM)
INCLUDE Irvine32.inc
.data
sysTime SYSTEMTIME <>
XYPos COORD <10,5>
consoleHandle DWORD ?
colonStr BYTE ":",0
.code
main PROC
; Get the standard output handle for the Win32 Console.
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    mov  consoleHandle,eax
; Set the cursor position and get the system time.
    INVOKE SetConsoleCursorPosition, consoleHandle, XYPos
    INVOKE GetLocalTime, ADDR sysTime
; Display the system time (hh:mm:ss).
    movzx eax,sysTime.wHour             ; hours
    call WriteDec
    mov  edx,OFFSET colonStr            ; ":"
    call WriteString
    movzx eax,sysTime.wMinute           ; minutes
    call WriteDec
    call WriteString
    movzx eax,sysTime.wSecond           ; seconds
    call WriteDec
    call Crlf
    call WaitMsg                        ; "Press any key..."
    exit
main ENDP
END main
```

| 단계 | 동작 |
| --- | --- |
| 1 | `GetStdHandle` 로 콘솔 출력 핸들을 얻음 |
| 2 | `SetConsoleCursorPosition` 으로 커서를 (X = 10, Y = 5)로 이동 (COORD 구조체 전달) |
| 3 | `GetLocalTime` 으로 현재 시간을 SYSTEMTIME 구조체에 채움 (주소 전달: `ADDR sysTime`) |
| 4 | `wHour`, `wMinute`, `wSecond` (WORD 필드)를 `movzx` 로 EAX에 확장해 `hh:mm:ss` 형식으로 출력 |

* 두 번째 `call WriteString` 은 EDX가 여전히 `colonStr` 을 가리키므로 `:` 를 한 번 더 출력함.

---

### 10. 구조체를 포함하는 구조체 (Structures Containing Structures)

구조체 안에 **다른 구조체의 인스턴스**를 포함할 수 있음.

```assembly
Rectangle STRUCT
    UpperLeft  COORD <>
    LowerRight COORD <>
Rectangle ENDS
```

```
Rectangle 메모리 배치 (8바이트)

offset: 0      2      4      6      8
        ┌──────┬──────┬──────┬──────┐
        │  X   │  Y   │  X   │  Y   │
        └──────┴──────┴──────┴──────┘
        └─ UpperLeft ─┘└─ LowerRight ┘
```

```assembly
rect1 Rectangle < >
rect2 Rectangle { }
rect3 Rectangle { {10,10}, {50,20} }
rect4 Rectangle < <10,10>, <50,20> >
```

* 안쪽 구조체의 초기값도 `< >` 또는 `{ }` 로 중첩해서 지정함.

```assembly
mov  rect1.UpperLeft.X, 10                  ; 직접 참조

mov  esi,OFFSET rect1
mov  (Rectangle PTR [esi]).UpperLeft.Y, 10  ; 간접 참조

mov  edi,OFFSET rect2.LowerRight
mov  (COORD PTR [edi]).X, 50                ; 안쪽 구조체 주소로 간접 참조
mov  edi,OFFSET rect2.LowerRight.X
mov  WORD PTR [edi], 50                     ; 필드 주소로 직접 접근
```

---

### 11. Example: 술 취한 사람의 걸음 (Drunkard's Walk)

교수가 좌표 (25, 25)에서 출발하여 **무작위 방향(북/남/동/서)** 으로 걸어가는 경로를 기록하는 프로그램.

#### Figure 10-1. Drunkard's walk, example path

* 그림은 격자(grid) 위에 그린 이동 경로임. 격자 가운데의 **회색 칸이 출발점**이고, 경로 끝의 **화살표가 마지막 위치**임.
* 출발점에서 위로 올라간 뒤 오른쪽으로 돌았다가 왼쪽으로 크게 이동하고, 마지막에 다시 위쪽으로 올라감.
* 이렇게 한 칸씩 **상하좌우 무작위로** 움직여 구불구불하고 불규칙한 경로가 만들어짐.

```assembly
; Drunkard's Walk (Walk.asm)
; Drunkard's walk program. The professor starts at
; coordinates 25, 25 and wanders around the immediate area.
INCLUDE Irvine32.inc
WalkMax = 50
StartX = 25
StartY = 25

DrunkardWalk STRUCT
    path COORD WalkMax DUP(<0,0>)
    pathsUsed WORD 0
DrunkardWalk ENDS

DisplayPosition PROTO currX:WORD, currY:WORD

.data
aWalk DrunkardWalk <>
.code
main PROC
    mov  esi,OFFSET aWalk
    call TakeDrunkenWalk
    exit
main ENDP

;------------------------------------------------------
TakeDrunkenWalk PROC
    LOCAL currX:WORD, currY:WORD
;
; Takes a walk in random directions (north, south, east,
; west).
; Receives: ESI points to a DrunkardWalk structure
; Returns:  the structure is initialized with random values
;------------------------------------------------------
    pushad
; Use the OFFSET operator to obtain the address of the
; path, the array of COORD objects, and copy it to EDI.
    mov  edi,esi
    add  edi,OFFSET DrunkardWalk.path
    mov  ecx,WalkMax                    ; loop counter
    mov  currX,StartX                   ; current X-location
    mov  currY,StartY                   ; current Y-location
Again:
    ; Insert current location in array.
    mov  ax,currX
    mov  (COORD PTR [edi]).X,ax
    mov  ax,currY
    mov  (COORD PTR [edi]).Y,ax
    INVOKE DisplayPosition, currX, currY
    mov  eax,4                          ; choose a direction (0-3)
    call RandomRange
    .IF eax == 0                        ; North
        dec currY
    .ELSEIF eax == 1                    ; South
        inc currY
    .ELSEIF eax == 2                    ; West
        dec currX
    .ELSE                               ; East (EAX = 3)
        inc currX
    .ENDIF
    add  edi,TYPE COORD                 ; point to next COORD
    loop Again
Finish:
    mov  (DrunkardWalk PTR [esi]).pathsUsed, WalkMax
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
    movzx eax,currX                     ; current X position
    call WriteDec
    mov  edx,OFFSET commaStr            ; "," string
    call WriteString
    movzx eax,currY                     ; current Y position
    call WriteDec
    call Crlf
    popad
    ret
DisplayPosition ENDP
END main
```

* **DrunkardWalk 구조체** = COORD 50개 배열(`path`, 200바이트) + 사용한 경로 수(`pathsUsed`, 2바이트).
* `OFFSET DrunkardWalk.path` 는 구조체 안에서 path 필드의 **오프셋(0)** 을 의미함 → `EDI = ESI + 0` 으로 path 배열의 시작 주소를 구함.
* `RandomRange(4)` 결과에 따라 이동 방향을 결정함.

| EAX | 방향 | 변화 |
| --- | --- | --- |
| 0 | North (북) | currY − 1 |
| 1 | South (남) | currY + 1 |
| 2 | West (서) | currX − 1 |
| 3 | East (동) | currX + 1 |

* 각 위치를 `path` 배열에 저장하고 `DisplayPosition` 으로 `X,Y` 형식으로 출력함 (예: `25,25` → `25,24` → `26,24` …). 실행할 때마다 경로가 달라짐.
* 마지막에 `(DrunkardWalk PTR [esi]).pathsUsed` 에 50을 저장함.

---

### 12. 공용체 선언과 사용 (Declaring and Using Unions)

구조체의 각 필드는 구조체 첫 바이트로부터 **서로 다른 오프셋**을 갖지만, 공용체의 모든 필드는 **같은 오프셋에서 시작**함. 공용체의 크기는 **가장 긴 필드의 길이**와 같음.

```assembly
unionname UNION                 structname STRUCT
    union-fields                    structure-fields
unionname ENDS                      UNION unionname
                                        union-fields
                                    ENDS
                                structname ENDS
```

* 오른쪽 형식처럼 구조체 안에 공용체를 **직접 정의**할 수도 있음.
* 공용체의 필드 선언은 구조체와 같은 규칙을 따르지만, **각 필드는 초기값을 하나만** 가질 수 있음.

```assembly
Integer UNION
    D DWORD 0
    W WORD  0
    B BYTE  0
Integer ENDS
```

```
Integer 공용체 메모리 배치 (4바이트)

offset: 0      1      2      3      4
        ┌──────┬──────┬──────┬──────┐
     D  │◄──────────── DWORD ──────►│
     W  │◄─── WORD ──►│             │
     B  │◄BYTE►│      │             │
        └──────┴──────┴──────┴──────┘
         세 필드가 모두 offset 0 에서 시작
```

#### 일관성 유지 (Be Consistent)

초기값을 쓴다면 **모두 같은 값**으로 하는 것이 좋음.

```assembly
Integer UNION
    D DWORD 1
    W WORD  5
    B BYTE  8
Integer ENDS

.data
myInt Integer <>
```

* 결과적으로 `myInt.D`, `myInt.W`, `myInt.B` 는 **모두 1** 이 됨. W와 B에 선언한 초기값(5, 8)은 어셈블러가 **무시**함 (같은 메모리를 공유하므로 첫 번째 필드의 초기값만 적용).

#### 공용체를 포함하는 구조체 (Structure Containing a Union)

```assembly
FileInfo STRUCT                 FileInfo STRUCT
    FileID Integer <>               UNION FileID
    FileName BYTE 64 DUP(?)             D DWORD ?
FileInfo ENDS                           W WORD ?
                                        B BYTE ?
                                    ENDS
                                    FileName BYTE 64 DUP(?)
                                FileInfo ENDS
```

* 왼쪽은 미리 정의한 `Integer` 공용체를 필드로 사용, 오른쪽은 구조체 안에 공용체를 직접 정의함. 두 방식 모두 크기는 4 + 64 = **68바이트**.

#### 공용체 변수 선언과 사용 (Declaring and Using Union Variables)

공용체 변수는 구조체 변수와 비슷하게 선언·초기화하지만, **초기값은 최대 하나만** 허용됨.

```assembly
val1 Integer <12345678h>
val2 Integer <100h>
val3 Integer <>
```

실행 문장에서 공용체 변수를 사용하려면 **변형 필드(variant field) 이름 중 하나**를 지정해야 함.

```assembly
mov  val3.B, al
mov  val3.W, ax
mov  val3.D, eax
```

#### 구조체를 포함하는 공용체

공용체 안에 구조체를 넣을 수도 있음. Windows API의 `INPUT_RECORD` 가 대표적인 예.

```assembly
INPUT_RECORD STRUCT
    EventType WORD ?
    ALIGN DWORD
    UNION Event
        KEY_EVENT_RECORD <>
        MOUSE_EVENT_RECORD <>
        WINDOW_BUFFER_SIZE_RECORD <>
        MENU_EVENT_RECORD <>
        FOCUS_EVENT_RECORD <>
    ENDS
INPUT_RECORD ENDS
```

* `EventType` 값에 따라 `Event` 공용체를 키보드·마우스·창 크기·메뉴·포커스 이벤트 중 하나의 구조체로 해석함. 다섯 구조체가 같은 메모리를 공유함.

---

## 10.2 매크로 (Macros)

### 1. 개요 (Overview)

**매크로 프로시저(macro procedure)** 는 이름이 붙은 어셈블리 문장 블록임. 매크로를 호출하면 그 코드의 **복사본이 호출한 위치에 직접 삽입**됨. 이런 자동 코드 삽입을 **인라인 확장(inline expansion)** 이라고 함.

#### 위치 (Placement)

* 매크로 정의는 보통 **소스 코드 앞부분**에 두거나, **별도 파일**에 두고 `INCLUDE` 지시어로 가져옴.
* 매크로는 어셈블러의 **전처리(preprocessing) 단계**에서 확장됨.

```assembly
PrintX MACRO                        ; 확장 결과
    mov  al,'X'            ──▶      mov  al,'X'
    call WriteChar                  call WriteChar
ENDM

.code
PrintX
```

| 구분 | 매크로 | 프로시저 |
| --- | --- | --- |
| 실행 방식 | 호출 위치에 코드가 **복사**됨 | `CALL` 로 한 곳의 코드로 **점프** |
| 처리 시점 | 어셈블 시 (전처리) | 실행 시 |
| 코드 크기 | 호출할 때마다 증가 | 한 번만 존재 |
| 속도 | CALL/RET 오버헤드 없음 | CALL/RET 오버헤드 있음 |

---

### 2. 매크로 정의 (Defining Macros)

```assembly
macroname MACRO parameter-1, parameter-2...
    statement-list
ENDM
```

#### 매개변수 (Parameters)

매크로 매개변수는 호출자가 전달하는 **텍스트 인자**의 이름 있는 자리표시자(placeholder)임. 인자가 실제로는 정수, 변수 이름 등이어도 전처리기는 이를 **텍스트로 취급**함.

#### mPutchar Example

```assembly
mPutchar MACRO char
    push eax
    mov  al,char
    call WriteChar
    pop  eax
ENDM
```

---

### 3. 매크로 호출 (Invoking Macros)

매크로 이름을 쓰고, 필요하면 뒤에 인자를 붙여 호출함.

```assembly
macroname argument-1, argument-2, ...
```

* 매크로 이름은 소스 코드에서 **그 위치보다 앞에 정의된** 매크로여야 함.
* 각 인자는 매크로의 매개변수를 대체하는 **텍스트 값**임.

#### Invoking mPutchar

슬라이드의 리스팅 파일(.LST) 예시. 왼쪽 숫자 `1` 은 **매크로 확장 단계(중첩 수준)** 를 나타냄.

```assembly
mPutchar 'A'                ; 호출
1   push  eax               ; 확장 결과
1   mov   al,'A'
1   call  WriteChar
1   pop   eax
```

루프 안에서 매크로를 호출한 경우:

```assembly
    mov  al,'A'                         mov  al,'A'
    mov  ecx,20                         mov  ecx,20
L1:                                 L1:
    mPutchar al   ; macro call  ──▶     mPutchar al
    inc  al                         1   push eax
    loop L1                         1   mov  al,al
                                    1   call WriteChar
                                    1   pop  eax
                                        inc  al
                                        loop L1
```

* 인자 `al` 이 텍스트 그대로 `char` 자리에 들어가 `mov al,al` 이 생성됨 (visible in the source listing file).
* 결과적으로 `A` 부터 20개 문자(`ABCDEFGHIJKLMNOPQRST`)를 출력함.

#### 매크로 디버깅 (Debugging Macros)

* 어셈블 후 **리스팅 파일(.LST)** 을 확인하여 각 매크로가 의도대로 확장되었는지 확인함.
* Visual Studio 디버거에서 프로그램을 실행하고, 디버깅 창을 오른쪽 클릭 → **Go to Disassembly** 를 선택하면 각 매크로 호출 뒤에 생성된 코드가 표시됨.

```assembly
mWriteAt 15,10,"Hi there"
    push edx
    mov  dh,0Ah                         ; row 10
    mov  dl,0Fh                         ; column 15
    call _Gotoxy@0 (401551h)
    pop  edx
    push edx
    mov  edx,offset ??0000 (405004h)    ; 매크로가 만든 문자열 레이블
    call _WriteString@0 (401D64h)
    pop  edx
```

---

### 4. 추가 매크로 기능 (Additional Macro Features)

#### 필수 매개변수 (Required Parameters)

**REQ** 한정자를 사용하면 매개변수를 필수로 지정할 수 있음. 해당 인자 없이 매크로를 호출하면 어셈블러가 **오류 메시지**를 표시함.

```assembly
mPutchar MACRO char:REQ
    push eax
    mov  al,char
    call WriteChar
    pop  eax
ENDM
```

#### 매크로 주석 (Macro Comments)

매크로 정의 안의 **일반 주석(`;`)** 은 매크로가 확장될 때마다 함께 나타남. **`;;`** 로 시작하는 주석은 정의에만 남고 확장 결과에는 나타나지 않음.

```assembly
mPutchar MACRO char:REQ
    push eax                ;; reminder: char must contain 8 bits
    mov  al,char
    call WriteChar
    pop  eax
ENDM
```

#### ECHO 지시어 (ECHO Directive)

**ECHO** 지시어는 프로그램이 **어셈블되는 동안** 문자열을 표준 출력에 씀.

```assembly
mPutchar MACRO char:REQ
    ECHO Expanding the mPutchar macro
    push eax
    mov  al,char
    call WriteChar
    pop  eax
ENDM
```

* 실행 시가 아니라 **어셈블 시**에 메시지가 출력됨 → 매크로가 확장되는 것을 확인할 때 유용함.

#### LOCAL 지시어 (LOCAL Directive)

매크로 정의에는 레이블이 있고, 코드에서 그 레이블을 자기 참조하는 경우가 많음.

```assembly
makeString MACRO text
    .data
    string BYTE text,0
ENDM
```

* `string` 이라는 이름의 변수를 선언하고 문자 배열로 초기화함.

---

### 5. LOCAL 사용 (Using LOCAL)

레이블 재정의 문제를 피하려면 매크로 안의 레이블에 **LOCAL** 지시어를 적용함.

**LOCAL 없이** 두 번 호출하면:

```assembly
makeString "Hello"
1   .data
1   string BYTE "Hello",0
makeString "Goodbye"
1   .data
1   string BYTE "Goodbye",0     ; error!  (string 레이블 중복 정의)
```

**LOCAL 사용** 시:

```assembly
makeString MACRO text
    LOCAL string
    .data
    string BYTE text,0
ENDM
```

```assembly
makeString "Hello"
1   .data
1   ??0000 BYTE "Hello",0
makeString "Goodbye"
1   .data
1   ??0001 BYTE "Goodbye",0
```

* LOCAL로 지정한 레이블은 확장될 때마다 **`??nnnn` 형태의 고유한 이름**으로 바뀌므로 중복 오류가 생기지 않음.

---

### 6. 코드와 데이터를 포함하는 매크로 (Macros Containing Code and Data)

매크로는 코드와 데이터를 **함께** 포함하는 경우가 많음.

```assembly
mWrite MACRO text
    LOCAL string                ;; local label
    .data
    string BYTE text,0          ;; define the string
    .code
    push edx
    mov  edx,OFFSET string
    call WriteString
    pop  edx
ENDM
```

```assembly
mWrite "Please enter your first name"
mWrite "Please enter your last name"
```

어셈블러의 확장 결과를 보면 각 문자열에 **고유한 레이블**이 할당되고, MOV 명령어도 그에 맞게 조정됨.

```assembly
    mWrite "Please enter your first name"
1   .data
1   ??0000 BYTE "Please enter your first name",0
1   .code
1   push edx
1   mov  edx,OFFSET ??0000
1   call WriteString
1   pop  edx
    mWrite "Please enter your last name"
1   .data
1   ??0001 BYTE "Please enter your last name",0
1   .code
1   push edx
1   mov  edx,OFFSET ??0001
1   call WriteString
1   pop  edx
```

---

### 7. 중첩 매크로 (Nested Macros)

다른 매크로 안에서 호출되는 매크로를 **중첩 매크로(nested macro)** 라고 함. 전처리기는 중첩 매크로 호출을 만나면 **그 자리에서 확장**함. 바깥 매크로에 전달된 매개변수는 중첩 매크로에 **그대로 전달**됨.

#### mWriteln Example

```assembly
mWriteln MACRO text
    mWrite text
    call Crlf
ENDM
```

```assembly
    mWriteln "My Sample Macro Program"
2   .data
2   ??0002 BYTE "My Sample Macro Program",0
2   .code
2   push edx
2   mov  edx,OFFSET ??0002
2   call WriteString
2   pop  edx
1   call Crlf
```

* 리스팅의 숫자가 **중첩 수준**을 나타냄: `2` = mWriteln 안의 mWrite가 확장된 코드, `1` = mWriteln 자체의 코드(`call Crlf`).
* 앞에서 `??0000`, `??0001` 을 사용했으므로 이번 레이블은 `??0002` 가 됨.

---

### 8. 교재의 매크로 라이브러리 (Using the Book's Macro Library, 32-Bit Mode Only)

#### Table 10-2. Macros in the Macros.inc Library

| 매크로 이름 | 매개변수 | 설명 |
| --- | --- | --- |
| **mDump** | varName, useLabel | 변수를 이름과 기본 속성으로 출력 |
| **mDumpMem** | address, itemCount, componentSize | 메모리 범위를 출력 |
| **mGotoxy** | X, Y | 콘솔 창 버퍼의 커서 위치 설정 |
| **mReadString** | varName | 키보드에서 문자열 입력 |
| **mShow** | itsName, format | 변수나 레지스터를 다양한 형식으로 출력 |
| **mShowRegister** | regName, regValue | 32비트 레지스터의 이름과 내용을 16진수로 출력 |
| **mWrite** | text | 문자열 리터럴을 콘솔 창에 출력 |
| **mWriteSpace** | count | 공백을 하나 이상 출력 |
| **mWriteString** | buffer | 문자열 변수의 내용을 콘솔 창에 출력 |

---

### 9. Example Program: 래퍼 (Wrappers)

라이브러리 프로시저를 감싸는 **래퍼(wrapper)** 매크로를 사용하는 예제.

```assembly
; Procedure Wrapper Macros (Wraps.asm)
; This program demonstrates macros as wrappers
; for library procedures. Contents: mGotoxy, mWrite,
; mWriteString, mReadString, and mDumpMem.
INCLUDE Irvine32.inc
INCLUDE Macros.inc                      ; macro definitions
.data
array DWORD 1,2,3,4,5,6,7,8
firstName BYTE 31 DUP(?)
lastName  BYTE 31 DUP(?)
.code
main PROC
    mGotoxy 0,0
    mWrite <"Sample Macro Program",0dh,0ah>
; Input the user's name.
    mGotoxy 0,5
    mWrite "Please enter your first name: "
    mReadString firstName
    call Crlf
    mWrite "Please enter your last name: "
    mReadString lastName
    call Crlf
; Display the user's name.
    mWrite "Your name is "
    mWriteString firstName
    mWriteSpace
    mWriteString lastName
    call Crlf
; Display the array of integers.
    mDumpMem OFFSET array, LENGTHOF array, TYPE array
    exit
main ENDP
END main
```

| 단계 | 동작 |
| --- | --- |
| 1 | (0,0)에 제목 "Sample Macro Program" 출력 |
| 2 | (0,5)로 이동 후 이름(first name)과 성(last name)을 입력받음 |
| 3 | "Your name is 이름 성" 형식으로 출력 (`mWriteSpace` 로 공백 1칸) |
| 4 | `mDumpMem` 으로 array의 8개 DWORD를 16진수 메모리 덤프로 출력 |

* 매크로를 쓰면 `mov edx,OFFSET ...` / `call ...` 같은 반복 코드를 **한 줄로** 줄일 수 있어 코드가 간결해짐.

---

## 10.3 조건부 어셈블리 지시어 (Conditional-Assembly Directives)

### 1. 조건부 어셈블리 지시어 목록

#### Table 10-3. Conditional-Assembly Directives

| 지시어 | 설명 |
| --- | --- |
| **IF** *expression* | expression이 참(0이 아님)이면 어셈블. 관계 연산자 LT, GT, EQ, NE, LE, GE 사용 가능 |
| **IFB** <*argument*> | argument가 **비어 있으면** 어셈블. 인자 이름은 `< >` 로 감싸야 함 |
| **IFNB** <*argument*> | argument가 **비어 있지 않으면** 어셈블. 인자 이름은 `< >` 로 감싸야 함 |
| **IFIDN** <*arg1*>,<*arg2*> | 두 인자가 **같으면** 어셈블. **대소문자 구분** |
| **IFIDNI** <*arg1*>,<*arg2*> | 두 인자가 **같으면** 어셈블. **대소문자 무시** |
| **IFDIF** <*arg1*>,<*arg2*> | 두 인자가 **다르면** 어셈블. 대소문자 구분 |
| **IFDIFI** <*arg1*>,<*arg2*> | 두 인자가 **다르면** 어셈블. 대소문자 무시 |
| **IFDEF** *name* | name이 **정의되어 있으면** 어셈블 |
| **IFNDEF** *name* | name이 **정의되어 있지 않으면** 어셈블 |
| **ENDIF** | 조건부 어셈블리 블록을 끝냄 |
| **ELSE** | 앞의 조건이 참이면 이전 문장만 어셈블, 거짓이면 ELSE부터 ENDIF까지 어셈블 |
| **ELSEIF** *expression* | 앞의 조건이 거짓이고 현재 expression이 참이면 ENDIF까지 어셈블 |
| **EXITM** | 매크로를 즉시 빠져나가 이후 문장이 확장되지 않게 함 |

* 이 지시어들은 **실행 시가 아니라 어셈블 시**에 평가됨 → 조건에 따라 코드를 **생성하거나 생성하지 않음**.

---

### 2. 누락된 인자 검사 (Checking for Missing Arguments)

매크로는 인자가 비어 있는지 검사할 수 있음. 인자 없이 `mWriteString` 을 호출하면:

```assembly
mWriteString
1   push edx
1   mov  edx,OFFSET
Macro2.asm(18) : error A2081: missing operand after unary operator
1   call WriteString
1   pop  edx
```

* `OFFSET` 뒤에 피연산자가 없어 어셈블 오류가 발생함.

피연산자 누락 오류를 막으려면 **IFB (if blank)** 지시어를 사용함. 매크로 인자가 비어 있으면 참을 반환함.

```assembly
mWriteString MACRO string
    IFB <string>
        ECHO -------------------------------------------
        ECHO *  Error: parameter missing in mWriteString
        ECHO *  (no code generated)
        ECHO -------------------------------------------
        EXITM
    ENDIF
    push edx
    mov  edx,OFFSET string
    call WriteString
    pop  edx
ENDM
```

어셈블 시 출력 화면:

```
Assembling: Macro2.asm
-------------------------------------------
*  Error: parameter missing in mWriteString
*  (no code generated)
-------------------------------------------
```

* 인자가 없으면 경고를 출력하고 `EXITM` 으로 매크로를 빠져나가므로 **잘못된 코드가 생성되지 않음**.

---

### 3. 기본 인자 초기값 (Default Argument Initializers)

매크로는 **기본 인자 초기값**을 가질 수 있음. 매크로를 호출할 때 인자가 없으면 기본 인자가 대신 사용됨.

```assembly
paramname := < argument >
```

```assembly
mWriteln MACRO text:=<" ">
    mWrite text
    call Crlf
ENDM
```

* `mWriteln` 만 호출하면 text = `" "` (공백 1칸)이 사용되어 빈 줄을 출력함.

---

### 4. 불리언 식 (Boolean Expressions)

| 연산자 | 의미 |
| --- | --- |
| **LT** | Less than (<) |
| **GT** | Greater than (>) |
| **EQ** | Equal to (=) |
| **NE** | Not equal to (≠) |
| **LE** | Less than or equal to (≤) |
| **GE** | Greater than or equal to (≥) |

---

### 5. IF, ELSE, ENDIF 지시어

IF 지시어 뒤에는 **상수 불리언 식**이 와야 함. 식에는 정수 상수, 기호 상수, 상수 매크로 인자를 쓸 수 있지만 **레지스터나 변수 이름은 쓸 수 없음** (어셈블 시에는 값을 알 수 없기 때문).

```assembly
IF expression                   IF expression
    statement-list                  statement-list
ENDIF                           ELSE
                                    statement-list
                                ENDIF
```

#### Example: mGotoxyConst Macro

`mGotoxyConst` 매크로는 **LT**, **GT** 연산자로 인자의 범위를 검사함. X와 Y는 상수여야 함.

```assembly
;-----------------------------------------------------
mGotoxyConst MACRO X:REQ, Y:REQ
;
; Sets the cursor position at column X, row Y.
; Requires X and Y coordinates to be constant expressions
; in the ranges 0 <= X < 80 and 0 <= Y < 25.
;-----------------------------------------------------
    LOCAL ERRS                  ;; local constant
    ERRS = 0
    IF (X LT 0) OR (X GT 79)
        ECHO Warning: First argument to mGotoxy (X) is out of range.
        ECHO ******************************************************
        ERRS = 1
    ENDIF
    IF (Y LT 0) OR (Y GT 24)
        ECHO Warning: Second argument to mGotoxy (Y) is out of range.
        ECHO ******************************************************
        ERRS = ERRS + 1
    ENDIF
    IF ERRS GT 0                ;; if errors found,
        EXITM                   ;; exit the macro
    ENDIF
    push edx
    mov  dh,Y
    mov  dl,X
    call Gotoxy
    pop  edx
ENDM
```

```
mGotoxyConst 흐름

  X 범위 검사 (0 ~ 79) ── 벗어남 → ECHO 경고, ERRS = 1
          │
  Y 범위 검사 (0 ~ 24) ── 벗어남 → ECHO 경고, ERRS + 1
          │
  ERRS > 0 ? ── 예 → EXITM (코드 생성 안 함)
          │ 아니오
  push edx / mov dh,Y / mov dl,X / call Gotoxy / pop edx  생성
```

* `LOCAL ERRS` 로 ERRS를 매크로 지역 상수로 만들어 다른 곳의 기호와 충돌하지 않게 함.
* 경고 메시지에는 "mGotoxy"라고 적혀 있지만 실제 매크로 이름은 mGotoxyConst임 (교재 원문 그대로).

---

### 6. IFIDN, IFIDNI 지시어 (The IFIDN and IFIDNI Directives)

**IFIDNI** 지시어는 두 기호(매크로 매개변수 이름 포함)를 **대소문자 구분 없이** 비교하여 같으면 참을 반환함.

```assembly
IFIDNI <symbol>, <symbol>
    statements
ENDIF
```

* **IFIDN** 의 문법도 같음 (대소문자 구분).

#### Example: mReadBuf

아래 `mReadBuf` 매크로에서 두 번째 인자는 **EDX가 될 수 없음**. 버퍼의 오프셋을 EDX에 넣을 때 값이 **덮어써지기** 때문임.

```assembly
;-----------------------------------------------------
mReadBuf MACRO bufferPtr, maxChars
;
; Reads from the keyboard into a buffer.
; Receives: offset of the buffer, count of the maximum
;     number of characters that can be entered. The
;     second argument cannot be edx or EDX.
;-----------------------------------------------------
    IFIDNI <maxChars>,<EDX>
        ECHO Warning: Second argument to mReadBuf cannot be EDX
        ECHO **************************************************
        EXITM
    ENDIF
    push ecx
    push edx
    mov  edx,bufferPtr
    mov  ecx,maxChars
    call ReadString
    pop  edx
    pop  ecx
ENDM
```

```assembly
mReadBuf OFFSET buffer,edx      ; 경고 출력, 코드 생성 안 함
```

* `mov edx,bufferPtr` 실행 후 `mov ecx,maxChars` (= `mov ecx,edx`)를 하면 최대 문자 수 대신 **버퍼 주소**가 ECX에 들어가는 문제가 생김.
* IFIDNI를 사용하므로 `edx`, `EDX`, `Edx` 모두 검출됨.

---

### 7. 특수 연산자 (Special Operators)

| 연산자 | 이름 |
| --- | --- |
| **&** | Substitution operator (치환 연산자) |
| **< >** | Literal-text operator (리터럴 텍스트 연산자) |
| **!** | Literal-character operator (리터럴 문자 연산자) |
| **%** | Expansion operator (확장 연산자) |

#### 치환 연산자 (Substitution Operator, &)

**&** 연산자는 매크로 안에서 매개변수 이름에 대한 **모호한 참조**를 해결함.

```assembly
.code
mShowRegister ECX
```

출력 결과:

```
ECX=00000101
```

```assembly
mShowRegister MACRO regName         mShowRegister MACRO regName
.data                               .data
tempStr BYTE " regName=",0          tempStr BYTE " &regName=",0
```

* 왼쪽처럼 쓰면 문자열 안의 `regName` 은 **그냥 글자**로 취급되어 `" regName="` 이 그대로 출력됨.
* 오른쪽처럼 `&regName` 으로 쓰면 매개변수가 **인자 텍스트로 치환**되어 `" ECX="` 가 됨.

---

### 8. 확장 연산자 (Expansion Operator, %)

**%** 연산자는 텍스트 매크로를 확장하거나 **상수 식을 텍스트 표현으로 변환**함.

```assembly
count = 10
sumVal TEXTEQU %(5 + count)         ; = "15"
```

* 상수 식 `5 + count` 를 계산한 결과 15를 **텍스트 "15"** 로 만듦.

```assembly
mGotoxyConst %(5 * 10), %(3 + 4)
```

```assembly
1   push edx
1   mov  dh,7
1   mov  dl,50
1   call Gotoxy
1   pop  edx
```

* 식이 먼저 계산되어 X = 50, Y = 7 이 매크로에 전달됨.

#### 줄 맨 앞의 % (% at Beginning of Line)

**%** 가 소스 코드 줄의 **첫 문자**이면, 전처리기는 같은 줄의 모든 텍스트 매크로와 매크로 함수를 확장함.

```assembly
.data
array DWORD 1,2,3,4,5,6,7,8
.code
ECHO The array contains (SIZEOF array) bytes
ECHO The array contains %(SIZEOF array) bytes
```

출력 결과 (둘 다 확장되지 않음):

```
The array contains (SIZEOF array) bytes
The array contains %(SIZEOF array) bytes
```

대신 **TEXTEQU** 로 `(SIZEOF array)` 를 담은 텍스트 매크로를 만들면 다음 줄에서 확장할 수 있음.

```assembly
TempStr TEXTEQU %(SIZEOF array)
%   ECHO The array contains TempStr bytes
```

```
The array contains 32 bytes
```

* `SIZEOF array` = 8 × 4 = **32**.

---

### 9. 줄 번호 표시 (Displaying the Line Number)

다음 **Mul32** 매크로는 처음 두 인자를 곱해 세 번째 인자에 결과를 반환함. 매개변수에는 레지스터, 메모리, 즉시값을 쓸 수 있음 (단, 결과(product)는 즉시값 불가).

```assembly
Mul32 MACRO op1, op2, product
    IFIDNI <op2>,<EAX>
        LINENUM TEXTEQU %(@LINE)
        ECHO --------------------------------------------------
%       ECHO *  Error on line LINENUM: EAX cannot be the second
        ECHO *  argument when invoking the MUL32 macro.
        ECHO --------------------------------------------------
        EXITM
    ENDIF
    push eax
    mov  eax,op1
    mul  op2
    mov  product,eax
    pop  eax
ENDM
```

Mul32는 중요한 조건 하나를 검사함: **EAX는 두 번째 인자가 될 수 없음** (`mov eax,op1` 에서 덮어써지기 때문). 이 매크로의 특징은 매크로를 **호출한 줄 번호**를 표시하여 문제를 찾고 고치기 쉽게 한다는 점임.

```assembly
LINENUM TEXTEQU %(@LINE)            ; @LINE = 현재 소스 줄 번호 → 텍스트로 변환
%   ECHO * Error on line LINENUM: EAX cannot be the second
                                    ; 줄 맨 앞 % → LINENUM 이 확장됨
MUL32 val1,eax,val3                 ; 40번째 줄에서 호출했다고 가정
```

어셈블 시 출력:

```
--------------------------------------------------
*  Error on line 40: EAX cannot be the second
*  argument when invoking the MUL32 macro.
--------------------------------------------------
```

---

### 10. 리터럴 텍스트 연산자 (Literal-Text Operator, < >)

**< >** 연산자는 하나 이상의 문자와 기호를 **하나의 텍스트 리터럴**로 묶음. 전처리기가 목록의 각 항목을 **별개의 인자로 해석하지 못하게** 함.

특히 문자열에 쉼표, 퍼센트(%), 앰퍼샌드(&), 세미콜론(;)처럼 **구분자나 연산자로 해석될 수 있는 특수 문자**가 있을 때 유용함.

```assembly
mWrite "Line three", 0dh, 0ah       ; 인자 3개로 해석 → 첫 번째만 text로 사용
mWrite <"Line three", 0dh, 0ah>     ; 하나의 인자로 전달 → 줄바꿈까지 포함
```

---

### 11. 리터럴 문자 연산자 (Literal-Character Operator, !)

**!** 연산자도 리터럴 텍스트 연산자와 비슷한 목적으로 만들어짐. 전처리기가 **미리 정의된 연산자를 일반 문자로** 취급하게 함.

```assembly
BadYValue TEXTEQU <Warning: Y-coordinate is !> 24>
```

* `!>` 가 없으면 `>` 가 텍스트의 끝으로 해석됨 → `!>` 로 `>` 를 **일반 문자**로 만듦.

#### Warning Message Example

%, &, ! 연산자가 함께 동작하는 예. BadYValue 기호가 정의되어 있다고 가정함.

```assembly
ShowWarning MACRO message
    mWrite "&message"
ENDM

.code
ShowWarning %BadYValue
```

출력 결과:

```
Warning: Y-coordinate is > 24
```

| 연산자 | 역할 |
| --- | --- |
| `%BadYValue` | 텍스트 매크로 BadYValue를 **확장**하여 내용 전달 |
| `"&message"` | 따옴표 안에서 매개변수를 **치환** |
| `!>` | `>` 를 텍스트 끝이 아닌 **일반 문자**로 처리 |

---

### 12. 매크로 함수 (Macro Functions)

**매크로 함수(macro function)** 는 어셈블리 문장 목록에 이름을 붙인다는 점에서 매크로 프로시저와 비슷하지만, **EXITM 지시어로 항상 상수(정수 또는 문자열)를 반환**한다는 점이 다름.

```assembly
IsDefined MACRO symbol
    IFDEF symbol
        EXITM <-1>              ;; True
    ELSE
        EXITM <0>               ;; False
    ENDIF
ENDM
```

* **EXITM** (exit macro) 지시어는 매크로의 이후 확장을 모두 중단함.

#### 매크로 함수 호출 (Invoking a Macro Function)

매크로 함수를 호출할 때는 인자 목록을 **괄호로 감싸야** 함.

```assembly
IF IsDefined( RealMode )                mov ax,@data
    mov  ax,@data           ──▶         mov ds,ax
    mov  ds,ax
ENDIF
```

* 어셈블러가 이 지점 이전에 RealMode의 정의를 이미 만났다면 두 MOV 명령어가 생성됨.

```assembly
Startup MACRO
    IF IsDefined( RealMode )
        mov  ax,@data
        mov  ds,ax
    ENDIF
ENDM
```

* IF 지시어를 **Startup** 이라는 매크로 안에 넣을 수도 있음.

```assembly
IF IsDefined( RealMode )
    INCLUDE Irvine16.inc
ELSE
    INCLUDE Irvine32.inc
ENDIF
```

* IsDefined 같은 매크로는 **여러 메모리 모델**용 프로그램을 설계할 때 유용함.

#### RealMode 기호 정의 (Defining the RealMode Symbol)

| 방법 | 결과 |
| --- | --- |
| 소스에 `RealMode = 1` 작성 | 실제 주소 모드(16비트)로 어셈블 |
| `ML -c -DRealMode=1 myProg.asm` | 명령줄 옵션 `-D` 로 기호 정의 → 16비트 |
| `ML -c myProg.asm` | RealMode 정의 없음 → 보호 모드(32비트) |

#### HelloNew Program

```assembly
; Macro Functions (HelloNew.asm)
INCLUDE Macros.inc
IF IsDefined( RealMode )
    INCLUDE Irvine16.inc
ELSE
    INCLUDE Irvine32.inc
ENDIF
.code
main PROC
    Startup
    mWrite <"This program can be assembled to run ",0dh,0ah>
    mWrite <"in both Real mode and Protected mode.",0dh,0ah>
    exit
main ENDP
END main
```

* 같은 소스 코드를 **실제 주소 모드와 보호 모드 모두**에서 어셈블할 수 있음.
* 32비트로 어셈블하면 Startup 매크로는 아무 코드도 생성하지 않음.

---

## 10.4 반복 블록 정의 (Defining Repeat Blocks)

### 1. 반복 블록 지시어 개요

MASM에는 문장 블록을 반복 생성하는 여러 루프 지시어가 있음: **WHILE, REPEAT, FOR, FORC**.

슬라이드의 원형 다이어그램 "Directives for Statement Block Repetition":

| 지시어 | 반복 기준 |
| --- | --- |
| **WHILE** | **불리언 식**이 참인 동안 반복 |
| **REPEAT** | **카운터 값**만큼 반복 |
| **FOR** | **기호(symbol) 목록**을 순회하며 반복 |
| **FORC** | **문자열의 문자**를 순회하며 반복 |

* 네 지시어 모두 **어셈블 시**에 문장을 반복 생성함 (실행 시 루프인 LOOP 명령어와 다름).

---

### 2. WHILE 지시어 (WHILE Directive)

**WHILE** 지시어는 특정 **상수 식이 참인 동안** 문장 블록을 반복함.

```assembly
WHILE constExpression
    statements
ENDM
```

#### Example: 피보나치 수 생성

```assembly
.data
val1 = 1
val2 = 1
DWORD val1                      ; first two values
DWORD val2
val3 = val1 + val2
WHILE val3 LT 0F0000000h
    DWORD val3
    val1 = val2
    val2 = val3
    val3 = val1 + val2
ENDM
```

* 0F0000000h보다 작은 피보나치 수를 DWORD로 생성함: `1, 1, 2, 3, 5, 8, 13, 21, ...`
* `val1`, `val2`, `val3` 는 `=` 로 정의한 **어셈블 시 기호 상수**이므로 값을 계속 바꿀 수 있음.

---

### 3. REPEAT 지시어 (REPEAT Directive)

**REPEAT** 지시어는 어셈블 시에 문장 블록을 **정해진 횟수만큼** 반복함.

```assembly
REPEAT constExpression
    statements
ENDM
```

* **constExpression** (부호 없는 상수 정수 식)이 반복 횟수를 결정함.

교재 예시 (슬라이드에는 문법만 있음):

```assembly
iVal = 10
REPEAT 100
    DWORD iVal          ; 10, 20, 30, ..., 1000
    iVal = iVal + 10
ENDM
```

---

### 4. FOR 지시어 (FOR Directive)

**FOR** 지시어는 **쉼표로 구분된 기호 목록**을 순회하며 문장 블록을 반복함.

```assembly
FOR parameter,<arg1,arg2,arg3,...>
    statements
ENDM
```

#### Student Enrollment Example

```assembly
COURSE STRUCT
    Number  BYTE 9 DUP(?)
    Credits BYTE ?
COURSE ENDS

; A semester contains an array of courses.
SEMESTER STRUCT
    Courses    COURSE 6 DUP(<>)
    NumCourses WORD ?
SEMESTER ENDS
```

```assembly
.data                                               ; 생성 결과
FOR semName,<Fall2013,Spring2014,Summer2014,Fall2014>   Fall2013   SEMESTER <>
    semName SEMESTER <>                         ──▶     Spring2014 SEMESTER <>
ENDM                                                    Summer2014 SEMESTER <>
                                                        Fall2014   SEMESTER <>
```

* 목록의 각 기호가 `semName` 자리에 들어가 SEMESTER 변수 4개가 만들어짐.
* SEMESTER 크기 = COURSE(10바이트) × 6 + WORD(2바이트) = **62바이트**.

---

### 5. FORC 지시어 (FORC Directive)

**FORC** 지시어는 **문자열의 문자**를 순회하며 문장 블록을 반복함. 문자열의 각 문자마다 루프가 한 번씩 실행됨.

```assembly
FORC parameter, <string>
    statements
ENDM
```

#### Example: Delimiters

```assembly
Delimiters LABEL BYTE
FORC code,<@#$%^&*!<!>>
    BYTE "&code"
ENDM
```

리스팅 파일 결과:

| 오프셋 | 값(16진수) | 생성된 문장 |
| --- | --- | --- |
| 00000000 | 40 | `BYTE "@"` |
| 00000001 | 23 | `BYTE "#"` |
| 00000002 | 24 | `BYTE "$"` |
| 00000003 | 25 | `BYTE "%"` |
| 00000004 | 5E | `BYTE "^"` |
| 00000005 | 26 | `BYTE "&"` |
| 00000006 | 2A | `BYTE "*"` |
| 00000007 | 3C | `BYTE "<"` |
| 00000008 | 3E | `BYTE ">"` |

* `!<`, `!>` 는 **리터럴 문자 연산자(!)** 로 `<`, `>` 를 일반 문자로 처리한 것 → `!` 자체는 생성되지 않음.
* `"&code"` 의 `&` 로 매 반복마다 현재 문자가 치환됨.
* `Delimiters LABEL BYTE` 로 9바이트 배열의 시작에 이름을 붙임.

---

## 10.5 주요 요약 및 학습 키워드 (Chapter Summary and Key Terms)

* **Structure (STRUCT / ENDS)**: 관련된 변수(필드)를 묶은 템플릿. 각 필드는 구조체 시작으로부터 오프셋을 가짐.

* **Field Initializers**: `?`(미정의), 문자열, 정수, `DUP` 배열로 필드 기본값 지정. 변수 선언 시 `< >` / `{ }` 로 일부 필드만 재정의 가능.

* **ALIGN**: 필드나 변수를 데이터 타입 경계에 맞춤. 정렬하면 패딩이 생기지만 접근 속도가 빨라짐 (Employee: 57 → 60바이트).

* **TYPE / SIZEOF / LENGTHOF**: 구조체 전체 또는 필드의 크기·원소 수를 구함.

* **Indirect Operand**: `(Employee PTR [esi]).Years` 처럼 PTR로 구조체 타입을 지정해야 함.

* **Nested Structure**: 구조체 안의 구조체 (`rect1.UpperLeft.X`).

* **Union (UNION / ENDS)**: 모든 필드가 오프셋 0에서 시작하여 메모리를 공유. 크기 = 가장 긴 필드, 초기값은 하나만 허용.

* **Macro Procedure (MACRO / ENDM)**: 호출 위치에 코드를 복사하는 인라인 확장. 어셈블러 전처리 단계에서 처리됨.

* **REQ / 기본 인자(`:=<>`)**: 필수 매개변수 지정 / 인자 누락 시 기본값 사용.

* **ECHO**: 어셈블 시 메시지 출력. **`;;` 주석**: 매크로 확장 결과에 나타나지 않음.

* **LOCAL**: 매크로 안의 레이블을 확장할 때마다 `??nnnn` 고유 이름으로 바꿔 중복 정의 방지.

* **Nested Macro**: 매크로 안에서 다른 매크로 호출. 리스팅의 숫자가 중첩 수준.

* **Macros.inc**: mWrite, mWriteString, mReadString, mGotoxy, mDumpMem 등 교재의 래퍼 매크로 라이브러리 (32비트 전용).

* **Conditional-Assembly Directives**: IF / IFB / IFNB / IFIDN(I) / IFDIF(I) / IFDEF / IFNDEF / ELSE / ELSEIF / ENDIF / EXITM. 어셈블 시 조건에 따라 코드 생성 여부 결정.

* **Boolean Operators**: LT, GT, EQ, NE, LE, GE (상수 식에서만 사용).

* **Special Operators**: `&`(치환), `< >`(리터럴 텍스트), `!`(리터럴 문자), `%`(확장 · 상수 식 → 텍스트).

* **@LINE**: 현재 소스 줄 번호. `%(@LINE)` 과 TEXTEQU로 오류 메시지에 줄 번호 표시.

* **Macro Function**: EXITM으로 상수를 반환하는 매크로. 호출 시 인자를 괄호로 감쌈 (`IsDefined( RealMode )`).

* **WHILE / REPEAT / FOR / FORC**: 어셈블 시 문장 블록을 반복 생성. 조건식 / 횟수 / 기호 목록 / 문자열의 문자 기준.
