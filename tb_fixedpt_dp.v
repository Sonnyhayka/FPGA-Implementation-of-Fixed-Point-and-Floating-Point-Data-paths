`timescale 1ns/1ps

module tb_fixedpt_dp;
// Parameters
localparam integer WIx = 8, WFx = 8, NX = WIx + WFx;
// Inputs
reg CLK = 0, RST = 1, CE = 1; // clock, reset, clock enable
reg signed [NX-1:0] x_in; // input x
wire signed [33-1:0] y_wide; // wide output
wire signed [NX-1:0] y_8_8; // 8.8 output
wire ovfl_mult, ovfl_add; // overflow flags

// DUT
fixedpt_datapath_x2_plus_x #(.WIx(WIx), .WFx(WFx)) DUT (.CLK(CLK), .RST(RST), .CE(CE),.x_in(x_in),.y_wide(y_wide),.y_8_8(y_8_8),.ovfl_mult(ovfl_mult),.ovfl_add(ovfl_add)
  );
// Clock
always #5 CLK = ~CLK; // 10ns clock period

// Test vectors
reg signed [NX-1:0] V [0:9];
initial begin 
    V[0]=16'b0000000010000101;
    V[1]=16'b0000011111010100;
    V[2]=16'b0000000010111101;
    V[3]=16'b0000001010110101;
    V[4]=16'b0000001001111111;
    V[5]=16'b1111110001010000;
    V[6]=16'b1111100101001000;
    V[7]=16'b0000000111011101;
    V[8]=16'b1111110101110000;
    V[9]=16'b0000001001100001;
  end
// Test procedure
  integer i;
  initial begin
    x_in = 0;
    repeat(2) @(posedge CLK); 
    RST = 0;
// feed one per clock cycle
    for (i = 0; i < 10; i = i + 1) begin
      @(posedge CLK);
      x_in <= V[i];
    end
// Hold value for a few cycles
    repeat(6) @(posedge CLK);
    $finish;
  end

endmodule
