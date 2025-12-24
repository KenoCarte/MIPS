`timescale 1ns / 1ps
module PCAdderBeq (
    input      [31:0] NextAddrDir,
    input      [31:0] EX32_2,
    output reg [31:0] NextAddrBeq
);
    always @(*) begin
        NextAddrBeq = NextAddrDir + EX32_2;
    end
endmodule
