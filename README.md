# UART Transmitter and Receiver using Verilog HDL
   UART (Universal Asynchronous Receiver Transmitter) is a serial communication protocol used to transfer data between two digital devices, such as microcontrollers, processors, sensors and peripheral devices.It converts parallel data into serial
data during transmission and converts received serial data back into parallel data. UART is called asynchronous because the transmitter and receiver do not share a common clock signal. Instead, both devices use predefined baud-rate settings to maintain communication timing. A typical UART interface consists of two main signals: TX (Transmit) and RX (Receive)

  UART communication transfers data one bit at a time using a predefined frame format. When no data is being transmitted, the TX line remains in the idle HIGH state. A communication frame begins with a START bit (LOW), followed by 5–9 data bits, usually 8 bits, transmitted LSB first. An optional parity bit may be included for basic error detection, followed by one or more STOP bits (HIGH). The receiver detects the start bit and samples incoming data near the center of each bit period using its local clock and baud-rate generator. 
  
## 1. Project Overview

This project implements a Universal Asynchronous Receiver/Transmitter (UART) communication controller using Verilog HDL.

The design consists of a UART Transmitter (TX) and UART Receiver (RX), enabling serial data transmission and reception between digital systems.

The project focuses on RTL design, finite state machines (FSM), baud-rate generation, serial data handling, synchronization, and functional simulation.

## 2. Project Objectives

- Design a UART transmitter using Verilog HDL.
- Design a UART receiver using Verilog HDL.
- Implement FSM-based TX and RX controllers.
- Generate baud-rate timing using clock counters.
- Implement asynchronous RX input synchronization.
- Verify serial data transmission and reception through simulation.
- Validate the design using simulation waveforms.

## 3. Design Specifications

| Parameter         | Value     |
| ----------------- | --------- |
| Clock Frequency   | 50 MHz    |
| Baud Rate         | 9600 bps  |
| Data Width        | 8 bits    |
| Start Bits        | 1         |
| Stop Bits         | 1         |
| Parity            | None      |
| Frame Format      | 8N1       |
| Clock Period      | 20 ns     |
| Clocks Per Bit    | 5208      |
| Data Transmission | LSB First |

## 4. UART Protocol

UART is an asynchronous serial communication protocol that transfers data one bit at a time.

Each UART frame consists of:

1. Idle bit – Logic HIGH
2. Start bit – Logic LOW
3. Eight data bits – Transmitted LSB first
4. Stop bit – Logic HIGH

        IDLE       START          DATA BITS (LSB FIRST)             STOP       IDLE
        HIGH       LOW                                               HIGH      HIGH

      ────────┐                                                    ┌────────────
              └───┬────┬────┬────┬────┬────┬────┬────┬────┬───────┘
                  │    │    │    │    │    │    │    │    │
                  0   D0   D1   D2   D3   D4   D5   D6   D7    1

## 5. System Architecture

The design consists of the following functional blocks:

### UART Transmitter (TX)

- IDLE, START, DATA and STOP FSM states.
- Baud-rate counter.
- Baud tick generation.
- 8-bit shift register.
- Bit counter.
- Busy status output.

#### TX Architecture

```mermaid
flowchart LR
    IN["clk, reset,<br>tx_start, data_in[7:0]"]:::io --> FSM
    subgraph TX["uart_tx"]
        FSM["Control FSM"]:::ctrl
        BAUD["Baud counter"]:::blk
        BIT["Bit counter"]:::blk
        SHIFT["Data register"]:::blk
        OUT["tx output register"]:::blk
        FSM <--> BAUD
        FSM <--> BIT
        FSM -->|load| SHIFT
        SHIFT --> OUT
        FSM --> OUT
    end
    OUT --> TXP["tx"]:::io
    FSM --> BUSY["busy"]:::io
    classDef io fill:#FFE0B2,stroke:#E65100,color:#000
    classDef ctrl fill:#D1C4E9,stroke:#4527A0,color:#000
    classDef blk fill:#BBDEFB,stroke:#0D47A1,color:#000
    classDef idle fill:#CFD8DC,stroke:#37474F,color:#000
    classDef start fill:#FFF59D,stroke:#F57F17,color:#000
    classDef data fill:#C8E6C9,stroke:#1B5E20,color:#000
    classDef stop fill:#FFCDD2,stroke:#B71C1C,color:#000
```

#### TX FSM

```mermaid
flowchart LR
    I((IDLE)):::idle -->|"tx_start = 1"| S((START)):::start
    S -->|"1 bit time"| D((DATA)):::data
    D -->|"next bit"| D
    D -->|"8th bit sent"| P((STOP)):::stop
    P -->|"1 bit time"| I
    classDef io fill:#FFE0B2,stroke:#E65100,color:#000
    classDef ctrl fill:#D1C4E9,stroke:#4527A0,color:#000
    classDef blk fill:#BBDEFB,stroke:#0D47A1,color:#000
    classDef idle fill:#CFD8DC,stroke:#37474F,color:#000
    classDef start fill:#FFF59D,stroke:#F57F17,color:#000
    classDef data fill:#C8E6C9,stroke:#1B5E20,color:#000
    classDef stop fill:#FFCDD2,stroke:#B71C1C,color:#000
```

### UART Receiver (RX)

- IDLE, START, DATA and STOP FSM states.
- Start-bit detection and validation.
- Mid-bit sampling.
- 8-bit data reception.
- Bit counter.
- Stop-bit checking.
- Framing-error detection

#### RX Architecture

```mermaid
flowchart LR
    RXP["rx"]:::io --> SYNC
    subgraph RX["uart_rx"]
        SYNC["2-flop synchronizer"]:::blk
        FSM["Control FSM"]:::ctrl
        BAUD["Baud counter"]:::blk
        BIT["Bit counter"]:::blk
        SHIFT["Shift register"]:::blk
        OUT["Output registers"]:::blk
        SYNC --> FSM
        SYNC --> SHIFT
        FSM <--> BAUD
        FSM <--> BIT
        FSM --> SHIFT
        SHIFT --> OUT
        FSM --> OUT
    end
    OUT --> RES["rx_data[7:0], rx_valid,<br>framing_error"]:::io
    classDef io fill:#FFE0B2,stroke:#E65100,color:#000
    classDef ctrl fill:#D1C4E9,stroke:#4527A0,color:#000
    classDef blk fill:#BBDEFB,stroke:#0D47A1,color:#000
    classDef idle fill:#CFD8DC,stroke:#37474F,color:#000
    classDef start fill:#FFF59D,stroke:#F57F17,color:#000
    classDef data fill:#C8E6C9,stroke:#1B5E20,color:#000
    classDef stop fill:#FFCDD2,stroke:#B71C1C,color:#000
```

#### RX FSM

```mermaid
flowchart LR
    I((IDLE)):::idle -->|"rx = 0"| S((START)):::start
    S -->|"half bit, rx = 0"| D((DATA)):::data
    S -->|"false start, rx = 1"| I
    D -->|"next bit"| D
    D -->|"8th bit sampled"| P((STOP)):::stop
    P -->|"1 bit time"| I
    classDef io fill:#FFE0B2,stroke:#E65100,color:#000
    classDef ctrl fill:#D1C4E9,stroke:#4527A0,color:#000
    classDef blk fill:#BBDEFB,stroke:#0D47A1,color:#000
    classDef idle fill:#CFD8DC,stroke:#37474F,color:#000
    classDef start fill:#FFF59D,stroke:#F57F17,color:#000
    classDef data fill:#C8E6C9,stroke:#1B5E20,color:#000
    classDef stop fill:#FFCDD2,stroke:#B71C1C,color:#000
```

### RX Synchronizer

- Two-flop synchronization.
- Synchronization of asynchronous RX input.
- Reduction of metastability propagation probability

## 6. Simulation and Verification

Functional simulation is performed using dedicated Verilog testbenches.

Verification includes:

- Clock generation.
- Reset operation.
- TX start request.
- Serial data transmission.
- RX data reception.
- Busy signal monitoring.
- Transmitted and received data comparison.
- Framing-error checking

## 7. Tools and Technologies

- Verilog HDL
- RTL Simulation: [Simulator name]
- Waveform Analysis: [GTKWave / Vivado]
- Version Control: Git and GitHub

## 8. Design Challenges

- Baud-rate generation and clock-cycle calculations.
- UART start-bit detection.
- Mid-bit sampling.
- FSM timing and state transitions.
- Correct LSB-first data handling.
- Testbench timing and waveform debugging.

## 9. Author

**Dineshkumar S**
