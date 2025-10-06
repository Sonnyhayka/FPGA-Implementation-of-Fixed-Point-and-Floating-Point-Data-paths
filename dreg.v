`timescale 1ns / 1ps
// D flip-flop with synchronous reset and clock enable
module dreg #(parameter integer W = 16)(
    input CLK,
    input RST,
    input CE,
    input signed [W-1:0] d,
    output reg signed [W-1:0] q
);
// On reset, output is 0. On clock edge, if CE is high, capture input d to output q.
    always @(posedge CLK) begin
        if (RST)
            q <= 0;
        else if (CE)
            q <= d;
    end
endmodule
