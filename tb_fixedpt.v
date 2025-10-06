`timescale 1ns/1ps

module tb_fixedpt;

  // Input formats from instructions
  parameter integer WI1 = 5, WF1 = 4;
  parameter integer WI2 = 7, WF2 = 3;
  parameter integer N1  = WI1 + WF1; // 9
  parameter integer N2  = WI2 + WF2; // 10

  // Inputs
  reg  signed [N1-1:0] in1;
  reg  signed [N2-1:0] in2;

  //Multiplier 
  parameter integer WIO_M = WI1 + WI2;
  parameter integer WFO_M = WF1 + WF2;
  wire signed [WIO_M+WFO_M-1:0] mult_out;
  wire mult_ovfl;

  fixedpt_mult #(
    .WI1(WI1), .WF1(WF1), .WI2(WI2), .WF2(WF2),
    .WIO(WIO_M), .WFO(WFO_M)
  ) U_MULT (
    .in1(in1), .in2(in2), .out(mult_out), .OVFL(mult_ovfl)
  );

  // Adder
  parameter integer MWI = (WI1 > WI2) ? WI1 : WI2;
  parameter integer MWF = (WF1 > WF2) ? WF1 : WF2;
  parameter integer WIO_A = MWI + 1;
  parameter integer WFO_A = MWF;
  wire signed [WIO_A+WFO_A-1:0] add_out;
  wire add_ovfl;

  fixedpt_add #(
    .WI1(WI1), .WF1(WF1), .WI2(WI2), .WF2(WF2),
    .WIO(WIO_A), .WFO(WFO_A)
  ) U_ADD (
    .in1(in1), .in2(in2), .out(add_out), .OVFL(add_ovfl)
  );

  // Constants
  localparam signed [N1-1:0] IN1_MAXPOS = (1 << (N1-1)) - 1;
  localparam signed [N1-1:0] IN1_MINNEG = (1 << (N1-1));
  localparam signed [N1-1:0] IN1_SM_POS = {{(N1-1){1'b0}}, 1'b1};
  localparam signed [N1-1:0] IN1_SM_NEG = {N1{1'b1}};

  localparam signed [N2-1:0] IN2_MAXPOS = (1 << (N2-1)) - 1;
  localparam signed [N2-1:0] IN2_MINNEG = (1 << (N2-1));
  localparam signed [N2-1:0] IN2_SM_POS = {{(N2-1){1'b0}}, 1'b1};
  localparam signed [N2-1:0] IN2_SM_NEG = {N2{1'b1}};

  // Different cases provided to test
  initial begin
    // largest + with largest +
    in1 = IN1_MAXPOS; in2 = IN2_MAXPOS; #10;
    // largest - with largest +
    in1 = IN1_MINNEG; in2 = IN2_MAXPOS; #10;
    // largest + with largest -
    in1 = IN1_MAXPOS; in2 = IN2_MINNEG; #10;
    // smallest + with largest +
    in1 = IN1_SM_POS; in2 = IN2_MAXPOS; #10;
    // smallest - with largest - 
    in1 = IN1_SM_NEG; in2 = IN2_MINNEG; #10;
    // largest - with largest -
    in1 = IN1_MINNEG; in2 = IN2_MINNEG; #10;
    // smallest + with smallest +
    in1 = IN1_SM_POS; in2 = IN2_SM_POS; #10;
    // smallest - with smallest -
    in1 = IN1_SM_NEG; in2 = IN2_SM_NEG; #10;
    // smallest + with smallest -
    in1 = IN1_SM_POS; in2 = IN2_SM_NEG; #10;

    $finish;
  end

endmodule
