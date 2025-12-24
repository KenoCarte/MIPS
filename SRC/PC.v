`timescale 1ns / 1ps
module PC (
    input             CLK,
    input             RST,
    input             EN,
    input      [31:0] NextAddr,
    output reg [31:0] CurAddr
);
    initial CurAddr = 32'h00000000;
    always @(posedge CLK or negedge RST) begin
        if (RST == 0) begin
            CurAddr <= 32'h00000000;
        end else begin
            if (EN == 1'b1) CurAddr <= NextAddr;
        end
    end
endmodule
