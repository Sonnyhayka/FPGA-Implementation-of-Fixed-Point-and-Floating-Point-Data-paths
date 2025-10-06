`timescale 1ns/1ps
module fixedpt_add #(
    parameter integer WI1 = 5, // default value for the integer length of input 1
    parameter integer  WF1  = 4, // default value for the fractional length of input 1
    parameter integer  WI2 = 7, // default value for the integer length of input 2
    parameter integer  WF2 = 3, // default value for the fractional length of input 2
    
    // max(WI)+1 integer bits, max(WF) fractional bits
    parameter integer WIO = ((WI1 > WI2) ? WI1 : WI2) + 1,
    parameter integer WFO = ((WF1 > WF2) ? WF1 : WF2)
)( 
    input  signed [WI1+WF1-1:0] in1,
    input  signed [WI2+WF2-1:0] in2,
    output signed [WIO+WFO-1:0] out,
    output OVFL
);

    // max integer and fractional lengths
    localparam integer MWI = (WI1 > WI2) ? WI1 : WI2;
    localparam integer MWF = (WF1 > WF2) ? WF1 : WF2;

    //Appending zeros to the operand with smaller WF
    localparam integer DWF1 = MWF - WF1;
    localparam integer DWF2 = MWF - WF2;

    wire signed [WI1+MWF-1:0] in1_mwf = {in1, {DWF1{1'b0}}}; // same value, more frac bits
    wire signed [WI2+MWF-1:0] in2_mwf = {in2, {DWF2{1'b0}}};

    // sign-extend the smaller integer to MWI
    localparam integer DWI1 = MWI - WI1;
    localparam integer DWI2 = MWI - WI2;

    wire signed [MWI+MWF-1:0] a_aligned =
        {{DWI1{in1_mwf[WI1+MWF-1]}}, in1_mwf};
    wire signed [MWI+MWF-1:0] b_aligned =
        {{DWI2{in2_mwf[WI2+MWF-1]}}, in2_mwf};

    // extend one extra sign bit for safe addition, then add
    localparam integer WINT_PRE = MWI + 1; // integer bits after this step
    localparam integer WSUM0    = WINT_PRE + MWF;// width of sum before frac adjustment

    wire signed [WSUM0-1:0] sum0 =
        {a_aligned[MWI+MWF-1], a_aligned} +
        {b_aligned[MWI+MWF-1], b_aligned};

    // build a value with integer width WINT_PRE and fractional width WFO
    localparam integer WSUM1 = WINT_PRE + WFO;
    wire signed [WSUM1-1:0] sum1;

    generate
        if (WFO > MWF) begin : g_frac_increase
            // zero-extend fractional part with (WFO-MWF) zeros
            assign sum1 = { sum0[WSUM0-1:MWF], sum0[MWF-1:0], {(WFO-MWF){1'b0}} };
        end else if (WFO < MWF) begin : g_frac_decrease
            // keep only WFO LSBs after the binary point
            wire signed [WSUM0-1:0] tmp = sum0 >>> (MWF - WFO); // arithmetic right shift
            assign sum1 = tmp[WSUM1-1:0];
        end else begin : g_frac_same
            assign sum1 = sum0;
        end
    endgenerate

    // Integer length to WIO and set overflow flag
    localparam integer WSUM2 = WIO + WFO;
    localparam integer DINT_DROP = (WINT_PRE > WIO) ? (WINT_PRE - WIO) : 0;

    generate
        if (WIO >= WINT_PRE) begin : g_int_expand
            // sign-extend on the left 
            assign out  = { { (WIO - WINT_PRE){sum1[WSUM1-1]} }, sum1 };
            assign OVFL = 1'b0;
        end else begin : g_int_shrink
            //Check that discarded MSBs are a sign-extension
            wire kept_sign = sum1[WSUM2-1]; // sign of kept result
            wire [DINT_DROP-1:0] upper = sum1[WSUM1-1:WSUM2];// discarded MSBs
            assign out  = sum1[WSUM2-1:0];
            assign OVFL = |(upper ^ {DINT_DROP{kept_sign}});
        end
    endgenerate

endmodule
