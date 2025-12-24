`timescale 1ns / 1ps
module DualConcatenator (
    input      [27:0] Addr28,
    input      [31:0] NextAddrDir,
    output reg [31:0] NextAddrJp
);
    always @(*) begin
        NextAddrJp = {NextAddrDir[31:28], Addr28};
    end
endmodule
