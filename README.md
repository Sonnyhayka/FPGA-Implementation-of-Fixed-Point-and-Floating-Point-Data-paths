# Assignment 1 – FPGA Implementation of Fixed-Point and Floating-Point Datapaths

## Overview
This project implements both **fixed-point** and **floating-point datapaths** in Verilog HDL for FPGA-based computation.  
The objective is to explore arithmetic design, parameterization, overflow handling, and hardware verification.  

The assignment is divided into two parts:

1. **Fixed-Point Datapath**
   - Implement and verify a **fixed-point adder** and **multiplier**.
   - Build a datapath to compute `y = x² + x`.
   - Integrate the design with MATLAB for verification.

2. **Floating-Point Datapath**
   - Implement a **floating-point multiplier** and **adder/subtractor**.
   - Handle normalization, bias adjustment, and overflow/underflow with saturation.
   - Validate using test vectors provided in the assignment.

---

## Part A – Fixed-Point Datapath

### Objectives
- Design parameterized **fixed-point adder** and **multiplier** modules.
- Align integer and fractional bits properly for arithmetic operations.
- Detect and assert overflow flags when necessary.
- Verify the complete datapath for `y = x² + x` using Verilog testbench and MATLAB.

---

### Module Description

#### Input and Output Ports
| Signal | Description | Bit Width |
|--------:|:-------------|:----------:|
| `in1` | First input operand | `[WI1+WF1-1:0]` |
| `in2` | Second input operand | `[WI2+WF2-1:0]` |
| `out` | Output signal | `[WIO+WFO-1:0]` |
| `OVF` | Overflow flag | 1-bit |

#### Parameters
- `WI1`: Integer width of input 1  
- `WF1`: Fractional width of input 1  
- `WI2`: Integer width of input 2  
- `WF2`: Fractional width of input 2  
- `WIO`: Integer width of output  
- `WFO`: Fractional width of output  

---

### Arithmetic Format Handling

#### Fractional Part
- If `WFO > max(WF1, WF2)` → zero-extend fractional bits.
- If `WFO < max(WF1, WF2)` → truncate fractional bits after binary point.

#### Integer Part
- If `WIO > max(WI1, WI2) + 1` → sign-extend integer bits.
- If `WIO < max(WI1, WI2) + 1` → saturate or set overflow flag.

---

### Overflow Detection Procedure
1. Align operands to same integer width (sign-extend smaller one).  
2. Align fractional bits (zero-extend smaller one).  
3. Perform addition or multiplication.  
4. If result exceeds allowed range → set `OVF = 1`.  

---

### Output Bitwidth Formulas
**For Addition:**
