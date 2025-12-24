`timescale 1ns / 1ps
module BarrelShifterE (
    input      [31:0] Ex32,
    output reg [31:0] EX32_2
);
    always @(*) begin
        EX32_2 = {Ex32[29:0], 2'b00};
    end
endmodule
