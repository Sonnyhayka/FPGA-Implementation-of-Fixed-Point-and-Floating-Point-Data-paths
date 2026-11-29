`timescale 1ns / 1ps
module fixedpt_mult #(
    parameter integer WI1 = 5, // default value for the integer length of input 1
    parameter integer  WF1  = 4, // default value for the fractional length of input 1
    parameter integer  WI2 = 7, // default value for the integer length of input 2
    parameter integer  WF2 = 3, // default value for the fractional length of input 2

    //Output for WI0 and WF0
    parameter integer  WIO = WI1 + WI2, // Default value for the integer length of the output
    parameter integer  WFO = WF1 + WF2 // Default value for the fractional length of the output
)
(
    input signed [WI1+WF1-1:0] in1, // first input signal
    input signed [WI2+WF2-1:0] in2, // second input signal
    output signed [WIO+WFO-1:0] out, // output signal
    output wire OVFL // overflow flag
);

// Total widths of inputs and output
localparam integer W1 = WI1 + WF1; // Width of input 1
localparam integer W2 = WI2 + WF2; // Width of input 2
localparam integer WOUT = WIO + WFO; // Product output width
localparam integer WFULL = W1 + W2; // Total length of the full product

// Product of multiplication
wire signed [WFULL-1:0] product = $signed(in1) * $signed(in2);

localparam integer WFP = WF1 + WF2;
localparam integer WS = ((WFULL > WOUT) ? WFULL : WOUT) + ((WFO > WFP) ? (WFO - WFP) : 0);
wire signed [WS-1:0] scaled = (WFO >= WFP) ? (product <<< (WFO - WFP)) : (product >>> (WFP - WFO));

// Assign the output with proper slicing
assign out = scaled[WOUT-1:0];

// Overflow detection
localparam integer DISC = WS - WOUT;

generate
    if (DISC > 0) begin : gen_ovf
        wire kept_sign = out[WOUT-1];
        wire [DISC-1:0] upper = scaled[WS-1:WOUT];
        assign OVFL = |(upper ^ {DISC{kept_sign}});
    end else begin : gen_no_ovf
         assign OVFL = 1'b0;
    end
endgenerate

endmodule
