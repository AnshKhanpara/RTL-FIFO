# Synchronous and Asynchronous FIFO Design

A collection of high-performance FIFO (First-In-First-Out) buffer designs implemented in Verilog HDL. This project includes both synchronous (single-clock) and asynchronous (multi-clock/CDC) FIFO implementations, optimized for reliability and high-speed data buffering.

## Features

### Synchronous FIFO
- **Architecture:** Optimized for internal SoC buffering where a single clock governs both read and write operations.
- **Parametric Design:** Supports configurable data width and buffer depth.
- **Flags:** Full, Empty, and Almost Full/Empty status signaling.
- **Performance:** Low-latency sequential logic with minimal gate delay.

### Asynchronous FIFO
- **Clock Domain Crossing (CDC):** Designed to safely transfer data between two independent, asynchronous clock domains.
- **Gray Code Counters:** Uses binary-to-gray conversion for read and write pointers to minimize synchronization errors.
- **Two-Stage Synchronization:** Implements 2-flop synchronizer chains for all cross-domain pointer signaling to mitigate metastability.
- **Reliable Handshaking:** Robust pointer comparison logic for accurate Full and Empty flag generation


## Verification
The designs have been verified using SystemVerilog testbenches with:
- **Directed Tests:** Verifying basic read/write cycles and pointer wrapping.
- **Randomized Traffic:** Testing under burst conditions and varying clock frequencies (for Async FIFO).
- **Corner Cases:** Validating behavior at full/empty boundaries and simultaneous operations.

## Tools Used
- **Language:** Verilog HDL / SystemVerilog
- **Simulation:** ModelSim / Vivado XSIM
- **Synthesis:** Vivado Design Suite

## License
This project is for educational and portfolio purposes.
