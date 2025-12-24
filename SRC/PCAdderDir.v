`timescale 1ns / 1ps
module PCAdderDir (
    input      [31:0] CurAddr,
    output reg [31:0] NextAddrDir
);
    always @(*) begin
        NextAddrDir = CurAddr + 4;
    end
endmodule
