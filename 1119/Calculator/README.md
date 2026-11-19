# 사칙연산과 레지스터 출력 (x86-64 Assembly)

두 개의 정수를 입력받아 **사칙연산(+, −, ×, ÷)의 결과**와 각 연산 직후 **AX, BX, CX, DX 레지스터의 내용**을 출력하는 어셈블리 프로그램입니다.

## 개발 환경

| 항목 | 내용 |
| --- | --- |
| OS | macOS (Apple Silicon, Rosetta 2로 x86-64 실행) |
| 어셈블러 | Apple clang 15 (GNU as 호환, Intel 문법) |
| 아키텍처 | x86-64 |
| 입출력 | C 표준 라이브러리 `scanf` / `printf` (Irvine32 대신 사용) |

> MASM과 Irvine32는 Windows 전용이라 macOS에서 실행할 수 없습니다. 그래서 같은 x86 명령어를 사용하면서 clang 어셈블러로 작성했습니다.

## 빌드 및 실행

```bash
clang -arch x86_64 calc.s -o calc
./calc
```

## 실행 화면

![실행 화면](images/result.png)

## 레지스터 사용

AX, BX, CX, DX는 16비트 레지스터이므로 입력 범위는 **−32768 ~ 32767** 입니다.

| 레지스터 | 용도 |
| --- | --- |
| **AX** | 첫 번째 수 → 연산 결과 (나눗셈은 **몫**) |
| **BX** | 두 번째 수 |
| **CX** | 연산 번호 (1 = 덧셈, 2 = 뺄셈, 3 = 곱셈, 4 = 나눗셈) |
| **DX** | 곱셈 결과의 **상위 16비트** / 나눗셈의 **나머지** (덧셈·뺄셈에서는 0) |

레지스터 값은 `AX=000Fh(15)` 처럼 **16진수(부호 없음)** 와 **10진수(부호 있음)** 로 함께 출력합니다.

## 코드 설명

전체 코드는 [calc.s](calc.s)에 있습니다.

### 1. 매크로 (10장 매크로 활용)

```assembly
.macro SAVE_REGS
    mov   word ptr [rip + regAX], ax
    mov   word ptr [rip + regBX], bx
    mov   word ptr [rip + regCX], cx
    mov   word ptr [rip + regDX], dx
.endm

.macro PRINT_REG name, var
    lea   rdi, [rip + fmtReg]
    lea   rsi, [rip + \name]
    movzx edx, word ptr [rip + \var]    # 16진수 출력용 (부호 없이 확장)
    movsx ecx, word ptr [rip + \var]    # 10진수 출력용 (부호 확장)
    xor   eax, eax
    call  _printf
.endm
```

* `printf` 를 호출하면 레지스터 값이 바뀌므로, **연산 직후** `SAVE_REGS` 로 AX~DX를 메모리에 저장한 뒤 출력합니다.
* `PRINT_REG` 는 저장된 값 하나를 출력합니다. 매크로 매개변수는 `\name` 처럼 참조합니다. MASM의 `MACRO` / `ENDM` 과 같은 역할입니다.
* **MOVZX**(0으로 확장)와 **MOVSX**(부호 확장)로 같은 16비트 값을 16진수용과 10진수용으로 각각 32비트로 확장합니다.

### 2. 덧셈 / 뺄셈

```assembly
    mov   ax, word ptr [rip + numA]
    mov   bx, word ptr [rip + numB]
    mov   cx, 1                         # 연산 번호
    xor   dx, dx                        # 사용하지 않음 → 0
    add   ax, bx
    seto  byte ptr [rip + ovf]          # 오버플로 여부 저장
    SAVE_REGS
```

* `ADD AX, BX` 결과가 AX에 저장됩니다. 뺄셈은 `SUB AX, BX` 로 같은 방식입니다.
* 결과가 16비트 부호 있는 범위를 넘으면 **Overflow 플래그(OF)** 가 1이 됩니다. `SETO` 로 OF 값을 저장해 두었다가 안내 문구를 출력합니다. (예: 30000 + 30000 → −5536)

### 3. 곱셈

```assembly
    mov   cx, 3
    imul  bx                            # DX:AX = AX * BX
    SAVE_REGS
```

* 16비트 `IMUL BX` 는 **DX:AX = AX × BX** 로 32비트 결과를 만듭니다. 상위 16비트는 DX, 하위 16비트는 AX에 들어갑니다.
* 출력할 때는 `(DX << 16) | AX` 로 32비트 값을 다시 조합합니다.

```
30000 × 30000 = 900000000 = 35A4E900h

        DX          AX
   ┌─────────┬─────────┐
   │  35A4h  │  E900h  │  → 35A4E900h = 900000000
   └─────────┴─────────┘
```

### 4. 나눗셈

```assembly
    mov   cx, 4
    cwd                                 # AX 를 DX:AX 로 부호 확장
    idiv  bx                            # AX = 몫, DX = 나머지
    SAVE_REGS
```

* `IDIV BX` 는 **DX:AX ÷ BX** 를 계산하므로, 먼저 **CWD** 로 AX의 부호를 DX까지 확장해야 합니다.
* 몫은 **AX**, 나머지는 **DX** 에 저장됩니다.
* 실행 중 오류(Divide Error)를 막기 위해 나누기 전에 두 경우를 검사합니다.
  * 두 번째 수가 **0** 인 경우
  * **−32768 ÷ −1** 인 경우 (몫 32768이 16비트 범위를 넘음)

### 5. 함수 호출 규칙과 레지스터 보존

* System V AMD64 호출 규칙에 따라 `printf` 인자를 `RDI`, `RSI`, `RDX`, `RCX`, `R8`, `R9` 순서로 전달합니다.
* **RBX는 callee-saved** 레지스터라서 `main` 시작 시 `push rbx` 로 저장하고 끝날 때 복원합니다.
* 함수를 호출할 때 `RSP` 가 16바이트 정렬되도록 `push rbp` / `push rbx` / `sub rsp, 8` 로 맞춥니다.
* `scanf` 의 반환값(읽은 항목 수)이 1이 아니면 "정수를 입력해야 합니다." 를 출력하고 종료합니다.

## 실행 예시

| 입력 | 덧셈 | 뺄셈 | 곱셈 | 나눗셈 |
| --- | --- | --- | --- | --- |
| 17, 5 | 22 | 12 | 85 | 몫 3, 나머지 2 |
| −17, 5 | −12 | −22 | −85 (DX = FFFFh) | 몫 −3, 나머지 −2 |
| 30000, 30000 | −5536 (오버플로) | 0 | 900000000 (DX:AX = 35A4E900h) | 몫 1, 나머지 0 |
| 7, 0 | 7 | 7 | 0 | 0으로 나눌 수 없음 |
