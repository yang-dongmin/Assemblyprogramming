# Review Question and Exercises

## Short Answer

1. STRUCT 지시어의 목적은 무엇인가요?
* What is the purpose of the STRUCT directive?
* Answer: 논리적으로 관련된 여러 변수(필드)를 하나로 묶는 **구조체의 템플릿(형식)** 을 정의합니다. STRUCT만으로는 메모리가 할당되지 않으며, 이 템플릿으로 구조체 변수를 선언할 때 메모리가 잡힙니다. 각 필드는 구조체 시작 위치로부터의 오프셋을 가집니다.




2. 다음 구조체가 정의되어 있다고 가정합니다. 각 선언이 올바른지 판단하세요.
* Assume that the following structure has been defined. State whether or not each of the following declarations is valid:
```assembly
RentalInvoice STRUCT
    invoiceNum BYTE 5 DUP(' ')
    dailyPrice WORD ?
    daysRented WORD ?
RentalInvoice ENDS

```
```assembly
a. rentals RentalInvoice <>
b. RentalInvoice rentals <>
c. march RentalInvoice <'12345',10,0>
d. RentalInvoice <,10,0>
e. current RentalInvoice <,15,0,0>

```
* Answer:

| 선언 | 판정 | 이유 |
| --- | --- | --- |
| a. `rentals RentalInvoice <>` | **올바름** | 모든 필드를 기본값으로 초기화 |
| b. `RentalInvoice rentals <>` | **틀림** | 변수 이름과 구조체 이름의 순서가 반대 (`변수이름 구조체이름 <...>` 순서여야 함) |
| c. `march RentalInvoice <'12345',10,0>` | **올바름** | invoiceNum = "12345"(5바이트), dailyPrice = 10, daysRented = 0 |
| d. `RentalInvoice <,10,0>` | **올바름** | 변수 이름이 없는 데이터 정의도 허용됨. invoiceNum은 기본값(공백 5개) 유지 |
| e. `current RentalInvoice <,15,0,0>` | **틀림** | 필드는 3개인데 초기값이 4개 → 초기값이 너무 많음 |




3. (참/거짓) 매크로는 데이터 정의를 포함할 수 없다.
* (True/False): A macro cannot contain data definitions.
* Answer: **거짓(False)**. 매크로는 코드와 데이터를 함께 포함할 수 있습니다. 예를 들어 `mWrite` 매크로는 `.data` 영역에 문자열을 정의하고 `.code` 영역에서 그 문자열을 출력합니다.




4. LOCAL 지시어의 목적은 무엇인가요?
* What is the purpose of the LOCAL directive?
* Answer: 매크로 안의 레이블을 **매크로가 확장될 때마다 고유한 이름**(`??0000`, `??0001`, …)으로 바꿔 줍니다. 같은 매크로를 여러 번 호출해도 **레이블 중복 정의 오류**가 생기지 않습니다.




5. 어셈블 단계에서 콘솔에 메시지를 표시하는 지시어는 무엇인가요?
* Which directive displays a message on the console during the assembly step?
* Answer: `ECHO`




6. 조건부 문장 블록의 끝을 표시하는 지시어는 무엇인가요?
* Which directive marks the end of a conditional block of statements?
* Answer: `ENDIF`




7. 상수 불리언 식에서 사용할 수 있는 관계 연산자를 모두 나열하세요.
* List all the relational operators that can be used in constant boolean expressions.
* Answer:

| 연산자 | 의미 |
| --- | --- |
| `LT` | Less than (<) |
| `GT` | Greater than (>) |
| `EQ` | Equal to (=) |
| `NE` | Not equal to (≠) |
| `LE` | Less than or equal to (≤) |
| `GE` | Greater than or equal to (≥) |




8. 매크로 정의에서 & 연산자의 목적은 무엇인가요?
* What is the purpose of the & operator in a macro definition?
* Answer: **치환 연산자(substitution operator)** 로, 매크로 매개변수에 대한 모호한 참조를 해결합니다. 특히 **문자열 리터럴 안에 매개변수 이름이 있을 때** 그 자리를 실제 인자로 치환합니다. 예: `tempStr BYTE " &regName=",0` 에서 `mShowRegister ECX` 로 호출하면 `" ECX="` 가 됩니다.




9. 매크로 정의에서 ! 연산자의 목적은 무엇인가요?
* What is the purpose of the ! operator in a macro definition?
* Answer: **리터럴 문자 연산자(literal-character operator)** 로, 전처리기가 **미리 정의된 연산자(`>`, `<`, `%`, `&` 등)를 일반 문자로** 취급하게 합니다. 예: `<Warning: Y-coordinate is !> 24>` 에서 `!>` 는 텍스트의 끝이 아니라 문자 `>` 입니다.




10. 매크로 정의에서 % 연산자의 목적은 무엇인가요?
* What is the purpose of the % operator in a macro definition?
* Answer: **확장 연산자(expansion operator)** 로, **텍스트 매크로를 확장**하거나 **상수 식을 계산하여 텍스트로 변환**합니다. 예: `sumVal TEXTEQU %(5 + count)` → `"15"`. 또한 줄의 첫 문자로 쓰면 그 줄의 모든 텍스트 매크로와 매크로 함수를 확장합니다 (`% ECHO The array contains TempStr bytes`).
