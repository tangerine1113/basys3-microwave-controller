# Basys3 FPGA 전자레인지 제어 모형

Basys3의 로터리 엔코더와 버튼으로 조리 시간을 설정하고, Verilog 상태 머신으로 타이머·모터 PWM·서보 문·FND·부저를 제어하는 실습 프로젝트입니다.

## 조작

| 입력 | 동작 |
| --- | --- |
| 로터리 엔코더 | 대기 상태에서 분·초 설정. 누르면 편집 항목 전환 |
| BTNL | 문이 닫히고 시간이 남아 있을 때 시작·재개 |
| BTND | 조리 일시정지 |
| BTNC | 대기·일시정지 중 문 열기·닫기. 조리 중에는 문을 열고 일시정지 |
| BTNR | 리셋 |
| SW[1:0] | 조리 모터 PWM 속도 선택 |

## 조리 상태 머신

```mermaid
flowchart TD
    R["READY · 시간 설정"] -->|"BTNL · 문 닫힘 · 설정 시간 있음"| C["COOK · 카운트다운과 모터 구동"]
    C -->|"BTND 또는 문 열기"| P["PAUSED · 시간 유지와 모터 정지"]
    P -->|"BTNL · 문 닫힘 · 남은 시간 있음"| C
    C -->|"남은 시간 0"| D["DONE · 문 열림, 멜로디, 0000 점멸"]
    D -->|"점멸 구간 완료"| R
```

완료 상태에서는 0.5초 간격으로 FND 표시를 토글하고 약 3초 뒤 대기 상태로 돌아갑니다.

## Vivado에서 열기

1. Basys3의 FPGA 디바이스 `xc7a35tcpg236-1`로 RTL 프로젝트를 만듭니다.
2. `tb_microwave_top.v`를 제외한 Verilog 소스를 Design Sources에 추가하고 [microwave_top.v](microwave_top.v)를 최상위 모듈로 지정합니다.
3. [microwave_basys3.xdc](microwave_basys3.xdc)를 Constraints에 추가합니다. 설계는 100 MHz 보드 클록을 사용합니다.
4. 시뮬레이션하려면 [tb_microwave_top.v](tb_microwave_top.v)를 Simulation Sources에 추가하고 `tb_microwave_top`을 시뮬레이션 최상위 모듈로 지정합니다.
