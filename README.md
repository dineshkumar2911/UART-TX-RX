# UART Transmitter (TX) and Receiver (RX) – RTL Design

## Project Overview

This project focuses on the RTL design and implementation of a UART (Universal Asynchronous Receiver Transmitter) communication interface using Verilog/SystemVerilog. It consists of two independent modules: UART Transmitter (TX) and UART Receiver (RX).

The UART TX module converts 8-bit parallel input data into serial data and transmits it using the standard 8N1 frame format. It uses an FSM-based controller, baud-rate counter, bit counter and shift register to manage the transmission sequence.

The UART RX module receives serial data, synchronizes the asynchronous input with the local system clock, detects the start bit, samples incoming data at the appropriate baud-rate intervals and reconstructs the original 8-bit parallel data.

Both modules use FSM-based control logic to manage their respective communication operations. The design focuses on synthesizable RTL, reliable data transfer, correct timing generation, register management and error handling.

**Key Features:**
- Independent UART TX and RX RTL modules.
- Standard 8-bit, no-parity, 1-stop-bit (8N1) frame format.
- LSB-first serial data transmission.
- FSM-based transmission and reception control.
- Baud-rate counter and bit-counter implementation.
- RX input synchronization.
- Start-bit detection and stop-bit validation.
- Simulation-based functional verification.

**Design Objective:** To understand and implement UART serial communication at RTL level, analyze FSM operation, verify timing behavior and explore important ASIC design considerations.

## 1.1 Introduction to UART

UART (Universal Asynchronous Receiver Transmitter) is a serial communication protocol used to exchange data between digital devices such as microcontrollers, processors, sensors and peripheral interfaces. It converts parallel data into serial data during transmission and converts serial data back into parallel data during reception.

Unlike synchronous protocols, UART does not require a shared clock between the transmitter and receiver. Both devices independently generate their timing using locally configured clock frequencies and baud rates.

###  UART Concepts

- **Asynchronous Communication:** TX and RX do not share a clock signal. Both devices must use compatible baud-rate settings.
- **Serial Communication:** Data is transferred one bit at a time over a serial signal line.
- **Full-Duplex Communication:** Transmission and reception can happen simultaneously using separate TX and RX lines.
- **Point-to-Point Communication:** A basic UART connection generally communicates between two devices.
- **LSB-First Transmission:** The least significant bit of the data word is transmitted first.
- **Frame-Based Communication:** Each data word is transmitted with start and stop bits, and optionally a parity bit.
- **Baud Rate:** Defines the communication symbol rate. For standard binary UART, one symbol represents one bit.

This project implements separate UART transmitter and receiver RTL modules using Verilog/SystemVerilog. The transmitter converts 8-bit parallel input data into serial format, while the receiver samples incoming serial data and reconstructs the original 8-bit parallel word.

---

## 1.2 UART Communication Terminology

| Terminology   | Description                                                                          |
| ------------- | ------------------------------------------------------------------------------------ |
| TX            | Transmitter block that sends serial data.                                            |
| RX            | Receiver block that receives serial data.                                            |
| TXD           | Serial data output from the transmitter.                                             |
| RXD           | Serial data input to the receiver.                                                   |
| Baud Rate     | Number of transmitted symbols per second.                                            |
| Bit Period    | Time duration of one transmitted bit.                                                |
| Start Bit     | LOW bit indicating the beginning of a frame.                                         |
| Stop Bit      | HIGH bit indicating the end of a frame.                                              |
| Data Bits     | Actual information bits transmitted in a frame.                                      |
| Parity Bit    | Optional bit used for basic error detection.                                         |
| LSB           | Least Significant Bit, transmitted first in UART.                                    |
| MSB           | Most Significant Bit, transmitted last in standard UART.                             |
| Idle State    | Default HIGH condition of the UART serial line.                                      |
| Bit Counter   | Tracks the number of transmitted or received data bits.                              |
| Baud Tick     | Timing pulse indicating a UART bit or sampling interval.                             |
| Oversampling  | Sampling the RX line multiple times per bit period to improve reception reliability. |
| TX Busy       | Indicates that the transmitter is currently transmitting a frame.                    |
| TX Done       | Indicates completion of a transmission.                                              |
| RX Valid      | Indicates that a complete received data word is available.                           |
| Framing Error | Indicates an invalid stop-bit condition.                                             |

---

## 1.3 UART Data Frame Format and Clock/Baud-Rate Calculations

### A. UART 8N1 Frame Format

This design uses the standard UART 8N1 configuration:

- 8 data bits
- No parity bit
- 1 stop bit

```text
        IDLE       START          DATA BITS (LSB FIRST)       STOP      IDLE

         1           0         D0 D1 D2 D3 D4 D5 D6 D7          1         1

       ────────┐                                                 ┌──────────
               └───┬────┬────┬────┬────┬────┬────┬────┬────┬────┘
                   │    │    │    │    │    │    │    │    │
                   0    D0   D1   D2   D3   D4   D5   D6   D7   1
```

| Frame Field | Logic | Function                                                   |
| ----------- | ----- | ---------------------------------------------------------- |
| Idle        | 1     | Keeps the serial line HIGH when communication is inactive. |
| Start       | 0     | Indicates the beginning of transmission.                   |
| D0–D7       | Data  | Carries the 8-bit information, LSB first.                  |
| Stop        | 1     | Indicates the end of the frame.                            |

### B. UART TX Frame Operation

1. The transmitter waits in the IDLE state until `tx_start` is asserted.
2. The 8-bit parallel input data is loaded into the TX shift register.
3. The transmitter drives the serial output LOW for one start-bit period.
4. The shift register transmits D0 through D7 sequentially, one bit per bit period.
5. The transmitter drives the output HIGH for the stop bit and completes the frame.

### C. UART RX Frame Operation

1. The receiver continuously monitors the synchronized RX input.
2. A falling edge indicates a possible start bit.
3. The receiver validates the start bit near its midpoint.
4. The receiver samples eight data bits at their respective bit centers.
5. The received bits are assembled into an 8-bit parallel data word.
6. The receiver checks the stop bit for a valid HIGH level.
7. The `rx_valid` signal indicates that a complete data word has been received.

### D. Clock and Baud-Rate Calculations

The UART baud-rate generator uses the local system clock (`F_clk`) to generate timing intervals for serial data transmission and reception.

**Assumed Design Parameters:**

| Parameter | Value |
|---|---:|
| System Clock (`F_clk`) | 50 MHz |
| Desired Baud Rate | 9600 bps |
| Data Bits | 8 |
| Start Bits | 1 |
| Stop Bits | 1 |
| Parity | Disabled |
| Frame Format | 8N1 |

#### 1. Bit Period Calculation

The bit period is the time required to transmit or receive one bit.

**Formula:**

$$T_{bit} = \frac{1}{Baud\ Rate}$$

For a baud rate of 9600:

$$T_{bit} = \frac{1}{9600}$$

$$\boxed{T_{bit} = 104.167\ \mu s}$$

Therefore, each UART data bit occupies approximately 104.167 microseconds.

#### 2. Clock Cycles Per Bit

The number of system-clock cycles required to generate one UART bit period is calculated using:

**Formula:**

$$N = \frac{F_{clk}}{Baud\ Rate}$$

Given:

- System clock = 50 MHz
- Baud rate = 9600 bps

**Calculation:**

$$N = \frac{50,000,000}{9600}$$

$$N = 5208.33$$

$$\boxed{N \approx 5208\ clock\ cycles}$$

Therefore, approximately 5208 system-clock cycles are required to generate one UART bit period.

#### 3. Baud-Rate Counter Calculation

The baud-rate counter generates a timing pulse after counting the required number of system-clock cycles.

**Formula:**

$$DIVISOR = \frac{F_{clk}}{Baud\ Rate}$$

Substituting the values:

$$DIVISOR = \frac{50,000,000}{9600}$$

$$DIVISOR = 5208.33$$

For an integer counter implementation, the divisor is rounded to 5208.

If the counter starts from zero and counts up to the terminal count:

$$COUNT\_MAX = DIVISOR - 1$$

$$COUNT\_MAX = 5208 - 1$$

$$\boxed{COUNT\_MAX = 5207}$$

**Counter Operation:**

1. The counter starts from zero.
2. It increments on every rising edge of the system clock.
3. When the counter reaches 5207, a baud tick is generated.
4. The counter resets to zero.
5. The process repeats to maintain the UART bit timing.

#### 4. Actual Baud-Rate Calculation

Since the counter uses an integer divisor, the generated baud rate may slightly differ from the desired baud rate.

**Formula:**

$$Baud_{actual} = \frac{F_{clk}}{DIVISOR}$$

Substituting the values:

$$Baud_{actual} = \frac{50,000,000}{5208}$$

$$\boxed{Baud_{actual} \approx 9600.61\ bps}$$

**Baud-Rate Error:**

$$Error(\%) = \frac{Baud_{actual}-Baud_{desired}}{Baud_{desired}}\times100$$

$$Error(\%) = \frac{9600.61-9600}{9600}\times100$$

$$\boxed{Error \approx 0.0064\%}$$

This represents a very small baud-rate error for the assumed clock and divisor.

#### 5. Complete UART Frame Duration

For the standard 8N1 format:

- 1 Start bit
- 8 Data bits
- 0 Parity bits
- 1 Stop bit

**Total Frame Bits:**

$$N_{frame} = 1+8+1$$

$$\boxed{N_{frame}=10\ bits}$$

**Frame Duration:**

$$T_{frame}=N_{frame}\times T_{bit}$$

$$T_{frame}=10\times104.167\ \mu s$$

$$\boxed{T_{frame}\approx1.04167\ ms}$$

Therefore, transmitting one complete 8-bit UART frame at 9600 baud takes approximately 1.04167 milliseconds.

#### 6. Summary of Calculated Values

| Parameter | Calculated Value |
|---|---:|
| System Clock | 50 MHz |
| Desired Baud Rate | 9600 bps |
| Bit Period | 104.167 µs |
| Clock Cycles Per Bit | 5208.33 |
| Integer Divisor | 5208 |
| Counter Terminal Count | 5207 |
| Actual Baud Rate | 9600.61 bps |
| Baud-Rate Error | 0.0064% |
| Total Frame Bits | 10 |
| Complete Frame Duration | 1.04167 ms |

**RTL Design Consideration:**

The above calculation assumes an integer-divisor baud-rate generator. The transmitter uses the generated baud tick to control the duration of each transmitted bit. The receiver uses its local baud-rate timing to sample incoming data near the center of each bit period.

For improved baud-rate accuracy, a fractional baud-rate generator can be implemented. If 16× oversampling is used in the receiver, its sampling clock must be generated at 16 times the desired baud rate.

**Note:** The counter values must be adjusted according to the actual RTL counter implementation, including its reset, terminal-count and clock-enable behavior.

## 1.4 UART TX and RX FSM State Explanations

### A. UART Transmitter FSM

The transmitter FSM controls the complete serial transmission sequence. A basic 8N1 transmitter can be implemented using four states.

#### 1. IDLE State

- The transmitter waits for a new transmission request through `tx_start`.
- The serial output `txd` remains HIGH during the idle condition.
- The TX shift register is loaded with the incoming parallel data when a valid request is accepted.
- The bit counter and baud-rate counter are initialized for a new frame.
- When `tx_start` is detected, the FSM transitions to the START state.

#### 2. START State

- The transmitter drives `txd` LOW to indicate the beginning of a UART frame.
- The start bit is maintained for one complete bit period.
- The baud-rate counter generates the timing tick used to control the start-bit duration.
- The FSM remains in this state until the required start-bit interval is completed.
- When the start-bit timing expires, the FSM transitions to the DATA state.

#### 3. DATA State

- The transmitter sends the data bits from the TX shift register.
- Data is transmitted one bit at a time, starting with D0 (LSB).
- The serial output remains stable during each bit interval.
- The bit counter increments after each completed data-bit interval.
- After transmitting all eight bits, the FSM transitions to the STOP state.

#### 4. STOP State

- The transmitter drives `txd` HIGH to generate the stop bit.
- The stop bit is maintained for the configured stop-bit duration.
- The baud-rate counter controls the stop-bit timing.
- After completing the stop-bit interval, the transmitter indicates that the frame is complete.
- The FSM returns to IDLE and updates the transmission status, such as `tx_done`.

### B. UART Receiver FSM

The receiver FSM controls start-bit detection, data sampling, stop-bit validation and completion of reception.

#### 1. IDLE State

- The receiver continuously monitors the synchronized RX input.
- The RX line is expected to remain HIGH when no frame is being transmitted.
- A falling edge on RX indicates a possible start bit.
- The receiver initializes the baud-rate sampling counter and bit counter.
- When a falling edge is detected, the FSM transitions to the START state.

#### 2. START State

- The receiver waits until approximately the middle of the detected start-bit interval.
- The synchronized RX input is sampled to validate the start bit.
- A LOW sample confirms a valid start bit.
- A HIGH sample indicates a possible false start, and the FSM returns to IDLE.
- After validating the start bit, the FSM transitions to the DATA state.

#### 3. DATA State

- The receiver waits for the center sampling point of each incoming data bit.
- The synchronized RX input is sampled at the configured baud-rate intervals.
- Each sampled bit is stored in the RX shift register in the correct bit order.
- The bit counter increments after each valid data-bit sample.
- After receiving eight data bits, the FSM transitions to the STOP state.

#### 4. STOP State

- The receiver waits for the expected stop-bit sampling point.
- The synchronized RX input is sampled to verify the stop-bit condition.
- A HIGH sample indicates a valid stop bit.
- A LOW sample indicates a framing error.
- The receiver completes the frame and proceeds to the completion or error-handling path.

---

## 1.5 UART Design Challenges

The following challenges must be considered while designing and implementing UART TX and RX RTL.

| Design Challenge           | Explanation                                                                                                             |
| -------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| Baud-Rate Accuracy         | TX and RX must operate with sufficiently compatible baud rates to avoid sampling errors.                                |
| Clock Synchronization      | RX is asynchronous to the local system clock and requires input synchronization to reduce metastability risk.           |
| Mid-Bit Sampling           | RX must sample data near the center of each bit period for reliable reception.                                          |
| False Start Detection      | Noise or glitches on RX can cause incorrect start-bit detection.                                                        |
| Back-to-Back Frames        | The receiver must handle consecutive frames without losing data.                                                        |
| Counter Management         | Incorrect counter initialization or terminal-count conditions can cause bit-position errors.                            |
| FSM Transition Errors      | Incorrect state transitions can produce missing, repeated or corrupted bits.                                            |
| Reset During Communication | Reset during active TX or RX must place the design into a known and safe state.                                         |
| Framing Errors             | An invalid stop bit must be detected and handled correctly.                                                             |
| Data Overwrite             | The RX output data must not be overwritten before the receiving logic consumes it, unless that behavior is intentional. |

---

## 1.6 Tools Used

The following tools can be used for RTL development, simulation, debugging and synthesis.

| Tool           | Purpose                                                                       |
| -------------- | ----------------------------------------------------------------------------- |
| Verilog        | RTL design and implementation of UART TX and RX.                              |
| RTL Simulator  | Functional simulation and verification of transmitter and receiver operation. |
| GTKWave        | Viewing and debugging UART simulation waveforms.                              |
| Verilator      | RTL linting and identifying coding issues.                                    |
| Yosys          | Logic synthesis and analysis of the synthesized design.                       |
| Git and GitHub | Version control, source-code management and project documentation.            |

&#x20;Author

&#x20; DINESHKUMAR S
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
- RTL Simulation: [Verilator/Gvim]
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
