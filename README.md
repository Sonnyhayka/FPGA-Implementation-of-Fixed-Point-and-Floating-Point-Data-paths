# Fixed-Point Datapath in Verilog

Assignment 1 for FPGA design. It has a fixed-point adder and multiplier you can size with parameters, and a small datapath built from them that computes `y = x² + x`.

This repo only has the fixed-point part. There is no floating-point code here.

## Files

- `fixedpt_adder.v` adds two fixed-point numbers that can have different formats.
- `fixedpt_mult.v` multiplies two fixed-point numbers.
- `dreg.v` is a register with reset and clock enable.
- `fixedpt_datapath.v` computes `y = x² + x` for an 8.8 input, with one register stage.
- `tb_fixedpt.v` tests the adder and multiplier.
- `tb_fixedpt_dp.v` tests the datapath.

## Formats

Each block takes `WI` (integer bits) and `WF` (fraction bits) for each input and for the output.

- If the output has fewer fraction bits, the extra ones are cut off. If it has more, zeros are added.
- If the output has fewer integer bits than the result needs, `OVFL` goes high.

The datapath gives you two outputs: `y_wide` (the full 17.16 result) and `y_8_8` (the same value cut down to 8.8).

## Run the tests

You need [Icarus Verilog](https://steveicarus.github.io/iverilog/).

Adder and multiplier:

```
iverilog -o tb_fixedpt fixedpt_adder.v fixedpt_mult.v tb_fixedpt.v
vvp tb_fixedpt
```

Datapath:

```
iverilog -o tb_dp dreg.v fixedpt_adder.v fixedpt_mult.v fixedpt_datapath.v tb_fixedpt_dp.v
vvp tb_dp
```

Both print `PASS` when every result matches the expected value, and stop with an error otherwise.
