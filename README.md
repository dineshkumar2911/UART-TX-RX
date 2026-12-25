# UART Transmitter and Receiver using Verilog HDL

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

## 5. System Architecture

The design consists of the following functional blocks:

### UART Transmitter (TX)
flowchart LR
    IN["clk, reset,<br>tx_start, data_in[7:0]"] --> FSM
    subgraph TX["uart_tx"]
        FSM["Control FSM"]
        BAUD["Baud counter"]
        BIT["Bit counter"]
        SHIFT["Data register"]
        OUT["tx output register"]
        FSM <--> BAUD
        FSM <--> BIT
        FSM -->|load| SHIFT
        SHIFT --> OUT
        FSM --> OUT
    end
    OUT --> TXP["tx"]
    FSM --> BUSY["busy"]

- IDLE, START, DATA and STOP FSM states.
- Baud-rate counter.
- Baud tick generation.
- 8-bit shift register.
- Bit counter.
- Busy status output.

### UART Receiver (RX)

- IDLE, START, DATA and STOP FSM states.
- Start-bit detection and validation.
- Mid-bit sampling.
- 8-bit data reception.
- Bit counter.
- Stop-bit checking.
- Framing-error detection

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
