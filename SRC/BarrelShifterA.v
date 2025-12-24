`timescale 1ns / 1ps
module BarrelShifterA (
    input      [31:0] Addr32,
    output reg [27:0] Addr28
);
    always @(*) begin
        Addr28 = {Addr32[25:0], 2'b00};
    end
endmodule
