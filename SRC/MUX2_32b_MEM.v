`timescale 1ns / 1ps
module MUX2_32b_MEM (
    input             choice,
    input      [31:0] in0,
    input      [31:0] in1,
    output reg [31:0] out
);
    always @(*) begin
        case (choice)
            1'b0: out = in0;
            1'b1: out = in1;
            default: out = 32'h00000000;
        endcase
    end
endmodule
