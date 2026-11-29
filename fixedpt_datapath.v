`timescale 1ns / 1ps
module fixedpt_datapath #(
    parameter integer WIx = 8, 
    parameter integer WFx = 8 
)(
    input CLK, input RST, input CE, // clock, reset, clock enable
    input  signed [WIx+WFx-1:0] x_in, // input x
    output signed [33-1:0] y_wide,  // wide output y
    output signed [WIx+WFx-1:0] y_8_8, //output y in 8.8 format
    output ovfl_mult, // overflow flag from multiplier
    output ovfl_add // overflow flag from adder
);
    // Multiplier parameters
    localparam integer NX   = WIx + WFx; // width of x
    localparam integer WIOm = WIx + WIx; // integer width of multiplier output
    localparam integer WFOm = WFx + WFx; // fractional width of multiplier output
    localparam integer Nm   = WIOm + WFOm; // total width of multiplier output
    // Adder parameters
    localparam integer WIOa = ((WIOm > WIx) ? WIOm : WIx) + 1; // integer width of adder output
    localparam integer WFOa = ((WFOm > WFx) ? WFOm : WFx); // fractional width of adder output
    localparam integer Na   = WIOa + WFOa; // total width of adder output
    
    // Multiplier
    wire signed [Nm-1:0] x_sq;
    fixedpt_mult #(
        .WI1(WIx), .WF1(WFx), .WI2(WIx), .WF2(WFx),
        .WIO(WIOm), .WFO(WFOm)
    ) U_MUL (
        .in1(x_in), .in2(x_in), .out(x_sq), .OVFL(ovfl_mult)
    );
    // Adder
    wire signed [Nm-1:0] x_sq_d;
    wire signed [NX-1:0] x_d;
    dreg #(.W(Nm)) U_D_M (.CLK(CLK), .RST(RST), .CE(CE), .d(x_sq), .q(x_sq_d));
    dreg #(.W(NX)) U_D_X (.CLK(CLK), .RST(RST), .CE(CE), .d(x_in), .q(x_d));

    // Adder
    wire signed [Na-1:0] y_sum;
    fixedpt_add #(.WI1(WIOm), .WF1(WFOm), .WI2(WIx), .WF2(WFx), .WIO(WIOa), .WFO(WFOa)) U_ADD (.in1(x_sq_d[WIOm+WFOm-1:0]), .in2(x_d[WIx+WFx-1:0]), .out(y_sum), .OVFL(ovfl_add));
    // Outputs
    assign y_wide = y_sum;
    assign y_8_8  = y_sum[WFOa+WIx-1:WFOa-WFx];
endmodule
