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
    input signed [WIF1+WF1-1:0] in1, // first input signal
    input signed [WIF2+WF2-1:0] in2, // second input signal
    output signed [WIO+WFO-1:0] out // output signal
    output OVFL // overflow flag
);


localparam int WIprod = WI1 + WI2; // Integer length of the product
localparam int WFprod = WF1 + WF2; // Fractional length of the product
localparam int Wprod = WIprod + WFprod +1 ; // Total length of the product


