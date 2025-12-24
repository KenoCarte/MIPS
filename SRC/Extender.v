`timescale 1ns / 1ps
module Extender (
    input             Extend,
    input      [15:0] CurI,
    output reg [31:0] ExRes
);
    always @(*) begin
        ExRes = Extend ? {{16{CurI[15]}}, CurI} : {16'h0000, CurI};
    end
endmodule
