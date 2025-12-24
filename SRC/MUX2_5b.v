`timescale 1ns / 1ps
module MUX2_5b (
    input            choice,
    input      [4:0] in0,
    input      [4:0] in1,
    output reg [4:0] out
);
    always @(*) begin
        case (choice)
            1'b0: out = in0;
            1'b1: out = in1;
            default: out = 5'b00000;
        endcase
    end
endmodule
