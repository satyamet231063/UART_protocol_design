# 📡 UART Protocol Design — VHDL / FPGA

<p align="center">
  <img src="https://img.shields.io/badge/Language-VHDL--2008-blueviolet?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/Board-Nexys%20A7-orange?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/Baud-9600-blue?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/Tests-5%20Passing-brightgreen?style=for-the-badge"/>
</p>

**Author:** Satyam Dubey | B.Tech ECE | MITS Gwalior (2023–2027)

---

## 🌐 [Open Full Interactive Portfolio →](./portfolio.html)
> *Open `portfolio.html` in your browser to see all 3 projects with live waveform screenshots — no setup required.*

---

## 📌 Project Overview

Full **UART (Universal Asynchronous Receiver-Transmitter)** implementation in VHDL. Features a complete TX and RX module with configurable baud rate, even/odd parity selection, framing error detection, mid-bit sampling for noise immunity, and a top-level loopback module for board self-test. Tested via 5-byte self-checking simulation and PuTTY terminal.

---

## 🗂 Repository Structure

```
Repo2_UART_Protocol/
│
├── src/
│   ├── uart_tx.vhd               ← TX FSM + baud generator + parity
│   ├── uart_rx.vhd               ← RX FSM + mid-bit sampling + sync
│   └── uart_top.vhd              ← Top-level loopback wrapper
│
├── tb/
│   └── uart_tb.vhd               ← 5-byte self-checking loopback TB
│
├── screenshots/
│   └── waveform_simulation.svg   ← Pre-generated TX→RX waveform ✅
│
├── simulation_output/
│   └── simulation_results.txt    ← Console output with timing data ✅
│
├── portfolio.html                 ← Full portfolio (open in browser) ✅
└── README.md
```

---

## 📐 UART Frame Format

```
 ┌──────┬───────┬────┬────┬────┬────┬────┬────┬────┬────┬────────┬──────┬──────┐
 │ IDLE │ START │ D0 │ D1 │ D2 │ D3 │ D4 │ D5 │ D6 │ D7 │ PARITY │ STOP │ IDLE │
 │  1   │   0   │ lsb│    │    │    │    │    │    │msb │  P     │  1   │  1   │
 └──────┴───────┴────┴────┴────┴────┴────┴────┴────┴────┴────────┴──────┴──────┘
          ◄──────────────── 104.17 µs per bit @ 9600 baud (50 MHz) ───────────────►
```

---

## ✨ Features

| Feature | Description |
|---|---|
| Baud Rate | Configurable via generic (9600 / 19200 / 115200) |
| Frame | Start + 8 data bits (LSB first) + parity + stop |
| Parity | Even or Odd — selectable via `PARITY_ODD` generic |
| TX Busy | `tx_busy` flag prevents mid-frame data corruption |
| Synchronizer | Double-flop RX — prevents metastability |
| Mid-bit Sample | Samples at centre of each bit for noise immunity |
| Framing Error | Detected when stop bit is not HIGH |
| Parity Error | Flags mismatch between received and calculated parity |
| Loopback | `uart_top.vhd` connects TX→RX for board self-test |
| PuTTY | Works with any serial terminal at 9600 baud 8N1 |

---

## 📊 Simulation Waveform

![Simulation Waveform](./screenshots/waveform_simulation.svg)

*Waveform shows TX→RX loopback for 0xAA, 0x55, 0xFF — rx_done pulses confirm correct data received.*

See full console output in [`simulation_output/simulation_results.txt`](./simulation_output/simulation_results.txt)

---

## 🔢 Baud Rate Table (50 MHz Clock)

| Baud Rate | Clock Divider | Bit Period | Frame Time |
|---|---|---|---|
| **9600** | **5208** | **104.17 µs** | **1.146 ms** ← Recommended |
| 19200 | 2604 | 52.08 µs | 0.573 ms |
| 115200 | 434 | 8.68 µs | 0.095 ms |

To change baud rate, only update the generic — no logic changes:
```vhdl
uart_tx_inst: uart_tx
    generic map (CLK_FREQ => 50_000_000, BAUD_RATE => 115200, ...)
```

---

## 🛠 How to Run in Vivado

### Step 1 — Create Project
```
File → New Project → RTL Project
Board: xc7a100tcsg324-1 (Nexys A7-100T)
```

### Step 2 — Add Files
```
Design Sources  → src/uart_tx.vhd, uart_rx.vhd, uart_top.vhd
Set Top Module  → uart_top
Sim Sources     → tb/uart_tb.vhd
```

### Step 3 — Run Simulation
```
Flow Navigator → Simulation → Run Behavioral Simulation
```

### Step 4 — Key Waveform Signals
```
tx_start, data_in[7:0], tx (serial line)
tx_busy, tx_done, rx_done
parity_error, framing_error, data_out[7:0]
```

---

## 🖥 PuTTY Board Test

1. Connect Nexys A7 via **micro-USB** (UART port, not JTAG)
2. Open Device Manager → find COM port
3. Open **PuTTY** → Serial → `COMx` → **9600 baud, 8 data, No parity, 1 stop**
4. Toggle **SW7–SW0** to set the ASCII byte to send
5. Press **BTNU** to transmit
6. Character appears in PuTTY terminal
7. Jumper **JA1 → JA2** for loopback: sent byte appears back on LEDs

---

## 🧪 Test Results

| Test | Byte Sent | Bit Pattern | RX Received | Parity Error | Framing Error |
|---|---|---|---|---|---|
| T1 | `0xAA` | `10101010` | `0xAA` ✓ | None ✅ | None ✅ |
| T2 | `0x55` | `01010101` | `0x55` ✓ | None ✅ | None ✅ |
| T3 | `0xFF` | `11111111` | `0xFF` ✓ | None ✅ | None ✅ |
| T4 | `0x00` | `00000000` | `0x00` ✓ | None ✅ | None ✅ |
| T5 | `0x48` | `01001000` | `0x48` ✓ | None ✅ | None ✅ |

**5/5 Tests Passing ✅**

---

## 🔗 Other Projects in This Series

| Project | Repository | Description |
|---|---|---|
| 🔐 Digital Lock | [Repo1_DigitalLockSystem](../Repo1_DigitalLockSystem/) | 5-state FSM password lock |
| 🚦 Traffic Light | [Repo3_TrafficLight](../Repo3_TrafficLight/) | 6-state FSM real-time controller |

---

## 🌐 Portfolio

**[Open Full Interactive Portfolio →](./portfolio.html)**

---

*⭐ Star this repo if it helped you learn FPGA design!*

**Satyam Dubey** | GitHub: [@satyamet231063](https://github.com/satyamet231063)
