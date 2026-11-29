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
fixedpt_datapath #(.WIx(WIx), .WFx(WFx)) DUT (.CLK(CLK), .RST(RST), .CE(CE),.x_in(x_in),.y_wide(y_wide),.y_8_8(y_8_8),.ovfl_mult(ovfl_mult),.ovfl_add(ovfl_add)
  );
// Clock
always #5 CLK = ~CLK; // 10ns clock period

integer errors = 0;
integer checks = 0;
reg signed [NX-1:0] x_cap;
reg rst_cap;
reg signed [32:0] y_exp;

always @(posedge CLK) begin
    x_cap = x_in;
    rst_cap = RST;
    #1;
    y_exp = x_cap * x_cap + x_cap * 256;
    if (!rst_cap && CE) begin
        checks = checks + 1;
        if (y_wide !== y_exp || y_8_8 !== y_exp[23:8] || ovfl_mult !== 1'b0 || ovfl_add !== 1'b0) begin
            $display("FAIL x=%0d: y_wide=%0d expected %0d, y_8_8=%h expected %h, ovfl %b%b", x_cap, y_wide, y_exp, y_8_8, y_exp[23:8], ovfl_mult, ovfl_add);
            errors = errors + 1;
        end
    end
end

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
    #2;
    if (errors != 0 || checks == 0) $fatal(1, "tb_fixedpt_dp: %0d errors in %0d checks", errors, checks);
    $display("tb_fixedpt_dp: PASS (%0d checks)", checks);
    $finish;
  end

endmodule
