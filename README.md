# QPSK Demodulator on Basys-3 FPGA

This repository contains a complete implementation of a QPSK (Quadrature Phase Shift Keying) demodulator using Verilog on the **Digilent Basys-3 Artix-7 FPGA**. The system receives modulated I/Q samples via UART, uses DSP blocks for multiply-accumulate operations with cosine/sine LUTs, and outputs demodulated binary symbols (2 bits per symbol).

---

## 🔧 Key Features

- **UART Communication**
  - Receives QPSK modulated 8-bit I and Q samples packed as [Sync (0xFF), I, Q].
  - Synchronization byte used to detect packet boundaries.

- **LUT-Based QPSK Demodulator**
  - 10-sample cosine/sine lookup tables.
  - Multiply-accumulate logic implemented using DSP slices.
  - Processes I and Q components over 10 samples each.

- **Finite State Machine (FSM)**
  - Controls UART synchronization, buffering, and demodulation stages.
  - Operates across multiple pipeline stages: input registration, multiplication, accumulation, and output decision.

- **MATLAB QPSK Modulator**
  - `qpsk_modulator.m` generates I/Q samples based on a given binary input bit stream.
  - Samples are quantized and transmitted via UART to the FPGA.

- **LED Output**
  - Displays the demodulated 2-bit output on Basys-3 LEDs for verification.
  
- **Testbench**
  - `top_tb.v` simulates UART reception, sampling, demodulation, and verifies the FSM state transitions and output logic.

---

## 📁 Repository Structure

qpsk-demodulator/

├── src/<br/>
│ ├── qpsk_demodulator.v # Core FSM with DSP and QPSK logic<br/>
│ ├── uart_rx.v # UART Receiver with 8N1 format<br/>
│ ├── baudrate_gen.v # 9600 baud generator for 100MHz clock<br/>
│ ├── reset_button.v # Debouncer for Basys-3 push button<br/>
│ ├── led_output.v # Bit output to LEDs<br/>
│ └── top.v # Top-level module<br/>
├── constraints/<br/>
│ └── basys-3_constraints.xdc # Pin constraints for Basys-3<br/>
├── testbench/<br/>
│ └── top_tb.v # Testbench for simulation<br/>
├── matlab/<br/>
│ └── qpsk_modulator.m # MATLAB script to generate and transmit QPSK data<br/>
├── images/<br/>
│ ├── testbench_waveform.png # GTKWave simulation output<br/>
│ └── basys3_setup.jpg<br/>
├── README.md<br/>
└── LICENSE

---

## 🧪 Simulation

The waveform below illustrates:
- UART reception of packets
- Correct population of I/Q buffers
- DSP multiply-accumulate steps
- Final decoded symbol appearing on `bit_out` with `bit_valid = 1`

![Simulation Waveform](document/testbench_waveform.png)

---

## 🔌 Hardware Demo

📷 _Insert an image of the Basys-3 board running the QPSK demodulator, showing UART connection and LEDs._

> **[Place your image in `document/basys3_setup.jpg`]**

---

## 🧠 How It Works

1. MATLAB generates a QPSK waveform using `qpsk_modulator.m`, and sends `[0xFF, I, Q]` for each symbol over UART.
2. The FPGA UART module receives data at 9600 baud, parsing the packets.
3. Samples are accumulated using DSP slices across a 10-sample cosine/sine LUT.
4. Final accumulated values for I and Q are analyzed:
   - Each quadrant determines the 2-bit symbol (`00`, `01`, `10`, or `11`).
5. The decoded symbol is made available on `bit_out` and shown on LEDs when `bit_valid` is high.

---

## 📊 Bit Mapping

| I Sign | Q Sign | Symbol |
|--------|--------|--------|
|   -    |   -    | `00`   |
|   -    |   +    | `01`   |
|   +    |   -    | `10`   |
|   +    |   +    | `11`   |

---

## 🖥️ Tools & Configuration

- **FPGA**: Digilent Basys-3 Artix-7 Board
- **Vivado Version**: 2023.1 (or compatible)
- **UART Baud Rate**: 9600 bps
- **MATLAB**: R2022a or later (with Instrument Control Toolbox for serial)

---

## ▶️ Running the Project

1. **Upload the Bitstream** to Basys-3 from Vivado.
2. **Run `qpsk_modulator.m`** from MATLAB to send modulated data.
3. **Observe LEDs** on Basys-3 for demodulated output.
4. Use simulation (`top_tb.v`) for behavioral validation before programming hardware.

---

## 📜 License

This project is licensed under the [MIT License](LICENSE).

---

## 🙋 Contact

Feel free to raise an issue or contact the author for suggestions, improvements, or contributions.
