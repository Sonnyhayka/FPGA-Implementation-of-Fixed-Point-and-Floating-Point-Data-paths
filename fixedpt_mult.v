module fixedpt_mult(

    parameter int WI1 = 5; // default value for the integer length of input 1
    parameter int WF1  = 4; // default value for the fractional length of input 1
    parameter int WI2 = 7; // default value for the integer length of input 2
    parameter int WF2 = 3; // default value for the fractional length of input 2

    //Output for WI0 and WF0
    parameter int WIO = WI1 + WI2; // Default value for the integer length of the output
    parameter int WFO = WF1 + WF2; // Default value for the fractional length of the output
)
(
    input signed [WI1+WF1-1:0] in1, // first input signal
    input signed [WI2+WF2-1:0] in2, // second input signal
    output signed [WIO+WFO-1:0] out, // output signal
    output wire OVFL // overflow flag
);

// Total widths of inputs and output
localparam int W1 = WI1 + WF1; // Width of input 1
localparam int W2 = WI2 + WF2; // Width of input 2
localparam int WOUT = WIO + WFO; // Product output width
localparam int WFULL = W1 + W2; // Total length of the full product

// Product of multiplication
wire signed [WFULL-1:0] product = $signed(in1) * $signed(in2);

// Assign the output with proper slicing
assign out = product[WOUT-1:0];

// Overflow detection
localparam int DISC = (WFULL > WOUT) ? (WFULL - WOUT) : 0;

generate
    if (DISC > 0) begin : gen_ovf
        wire kept_sign = out[WOUT-1];
        wire [DISC-1:0] upper = product[WFULL-1:WOUT];
        assign OVFL = |(upper ^ {DISC{kept_sign}});
    end else begin : gen_no_ovf
         assign OVFL = 1'b0;
    end
endgenerate

endmodule