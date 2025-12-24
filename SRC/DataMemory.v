`timescale 1ns / 1ps
module DataMemory (
    input         CLK,
    input         RD,
    input         WR,
    input  [31:0] Addr,
    input  [31:0] MemIn,
    output [31:0] MemOut
);
    reg  [ 7:0] RAM [0:63];
    reg  [31:0] LTRead;
    wire [ 5:0] addr = Addr[5:0];
    wire [ 5:0] base = {addr[5:2], 2'b00};
    wire        CKRead = (RD == 1'b1) && (WR == 1'b0);
    wire        CKWrite = (WR == 1'b1) && (RD == 1'b0);
    wire        CKLock = (RD == 1'b0) && (WR == 1'b0);
    wire [31:0] DataRead = {RAM[base+0], RAM[base+1], RAM[base+2], RAM[base+3]};
    assign MemOut = CKRead ? DataRead : (CKLock ? LTRead : 32'h00000000);
    always @(negedge CLK) begin
        if (CKWrite) begin
            RAM[base+0] <= MemIn[31:24];
            RAM[base+1] <= MemIn[23:16];
            RAM[base+2] <= MemIn[15:8];
            RAM[base+3] <= MemIn[7:0];
        end
        if (CKRead) begin
            LTRead <= DataRead;
        end
    end
endmodule
