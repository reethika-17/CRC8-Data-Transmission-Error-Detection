# CRC-8 Error Detection

A hardware-efficient Verilog implementation of a 16-bit data frame transmitter and receiver using **CRC-8** for error detection. The system includes a frame generator (encoder), an error injection module for verification, and a checker (decoder).

## System Architecture

The design consists of three primary modules interconnected in a pipeline:

1. **`crc8_generator`**: Accepts 16-bit input data, computes an 8-bit CRC checksum using the polynomial $x^8 + x^2 + x + 1$, and outputs a combined 24-bit frame.
2. **`error_injector`**: Synthetically flips a single bit within the 24-bit frame based on a given index position to test error-handling capabilities.
3. **`crc8_checker`**: Decodes the received 24-bit frame, recomputes the remainder, and flags an error if the remainder is non-zero.

---

## Specifications

| Parameter | Value | Description |
| :--- | :--- | :--- |
| **Polynomial** | `8'h07` ($x^8 + x^2 + x + 1$) | Standard CRC-8 divisor (`9'b1_0000_0111`) |
| **Input Data Width** | 16 bits | Payload size |
| **Checksum Width** | 8 bits | Appended CRC remainder |
| **Total Frame Width** | 24 bits | `[Data (15:0) \| CRC (7:0)]` |
| **Latency** | 1 Clock Cycle per stage | Sequential registration on `posedge clk` |

---

## Hardware Modules

### 1. Generator (`crc8_generator.v`)
Computes the checksum using a combinatorial shift-and-XOR loop over the 16-bit payload and registers the completed 24-bit frame.
* **Inputs:** `clk`, `rst`, `en`, `data_in[15:0]`
* **Outputs:** `frame_out[24:0]`

### 2. Error Injector (`error_injector.v`)
A purely combinatorial testing utility that XORs a single-bit mask into the data path when triggered.
* **Inputs:** `byte_in[24:0]`, `inject`, `position[4:0]`
* **Outputs:** `byte_out[24:0]`

### 3. Checker (`crc8_checker.v`)
Divides the incoming 24-bit frame by the divisor polynomial. Asserting the `error` flag if the remainder does not equal zero.
* **Inputs:** `clk`, `rst`, `en`, `frame_in[24:0]`
* **Outputs:** `crc_remainder[7:0]`, `error`

---

## Simulation & Verification

The included testbench (`tb_crc8.v`) runs two definitive scenarios to validate functionality:

* **Test Case 1 (No Error):** Transmits data `16'hA55A`. The checker verifies the frame is clean, confirming the polynomial division yields `8'h00` and `error = 0`.
* **Test Case 2 (Error Injection):** Transmits data `16'hA55A` while asserting `inject = 1` at a targeted bit position. The checker successfully catches the mismatch, producing a non-zero remainder and asserting `error = 1`.
