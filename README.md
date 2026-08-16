# SystemVerilog Week 2 Tasks

This repository contains SystemVerilog design and verification tasks for Week 2, focusing on basic combinational logic and standard bus protocols.

## Directory Structure

- **`task1/`**: Basic ALU (Adder)
- **`task2/`**: APB (Advanced Peripheral Bus) Slave Interface
- **`week2Tasks.pdf` / `week2Tasks.docx`**: Task descriptions and requirements.

---

## Task 1: Basic ALU (Adder)
Located in the `task1/` directory, this task implements a simple arithmetic logic unit that performs addition.

### Files
- `alu_design.sv`: The RTL design of a 4-bit adder. It takes two 4-bit inputs (`a` and `b`) and produces a 5-bit `sum`.
- `tb_alu_design.sv`: The testbench used to verify the correct functionality of the ALU design.

### Features
- 4-bit input data width.
- 5-bit output data width to accommodate carry-out.
- Combinational logic implementation.

---

## Task 2: APB Slave Interface
Located in the `task2/` directory, this task implements a peripheral that communicates using the AMBA APB (Advanced Peripheral Bus) protocol.

### Files
- `apb_design.sv`: The RTL design of the APB slave.
- `tb_apb_deisgn.sv`: The testbench for simulating and verifying the APB slave read and write operations.

### Features
- Standard APB signals (`pclk`, `presetn`, `psel`, `penable`, `pwrite`, `paddr`, `pwdata`, `prdata`, `pready`).
- Contains four 32-bit memory-mapped registers.
- Always ready (`pready = 1'b1`).
- Supports single-cycle read and write operations based on the APB protocol state machine (Setup and Access phases).
- Synchronous active-low reset.

---

## How to Run
To simulate these designs, you can use any standard SystemVerilog simulator (e.g., ModelSim, QuestaSim, Xcelium, Vivado, or open-source tools like Verilator/Icarus Verilog).

1. Compile the design file (`*_design.sv`).
2. Compile the corresponding testbench file (`tb_*.sv`).
3. Run the simulation and observe the waveforms or terminal output to verify functionality.
