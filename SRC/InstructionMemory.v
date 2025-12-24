`timescale 1ns / 1ps
module InstructionMemory (
    input  [31:0] InstAddr,
    output [31:0] InstCode
);
    reg [7:0] ROM[0:95];
    wire [6:0] base = {InstAddr[6:2], 2'b00};
    initial begin
        $readmemb("D:/Program1/MIPS/test_instructions.txt", ROM);
    end
    assign InstCode[31:24] = ROM[base+0];
    assign InstCode[23:16] = ROM[base+1];
    assign InstCode[15:8]  = ROM[base+2];
    assign InstCode[7:0]   = ROM[base+3];
endmodule
