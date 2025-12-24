`timescale 1ns / 1ps
module ControlUnit (
    input      [5:0] Opcode,
    input      [5:0] Funct,
    input            Zero,
    input            Sign,
    output reg       EN,
    output reg       RegDst,
    output reg       RegWrite,
    output reg       ALUSrc,
    output reg       MemRead,
    output reg       MemWrite,
    output reg       Mem2Reg,
    output reg       Extend,
    output reg [1:0] PCSrc,
    output reg [2:0] ALUOp
);
    always @(*) begin
        EN = 1'b0;
        RegDst = 1'b0;
        RegWrite = 1'b0;
        ALUSrc = 1'b0;
        MemRead = 1'b0;
        MemWrite = 1'b0;
        Mem2Reg = 1'b0;
        Extend = 1'b0;
        PCSrc = 2'b00;
        ALUOp = 3'b000;
        case (Opcode)
            6'b000000: begin  // R-type
                EN = 1'b1;
                RegWrite = 1'b1;
                case (Funct)
                    6'b100000: ALUOp = 3'b000;  // add
                    6'b100010: ALUOp = 3'b001;  // sub
                    6'b100100: ALUOp = 3'b010;  // and
                    6'b100101: ALUOp = 3'b011;  // or
                    6'b101010: ALUOp = 3'b100;  // slt
                    default:   ALUOp = 3'b000;
                endcase
            end
            6'b100011: begin  // lw
                EN = 1'b1;
                RegWrite = 1'b1;
                ALUSrc = 1'b1;
                MemRead = 1'b1;
                Mem2Reg = 1'b1;
                Extend = 1'b1;
                RegDst = 1'b1;
                ALUOp = 3'b000;
            end
            6'b101011: begin  // sw
                EN = 1'b1;
                ALUSrc = 1'b1;
                MemWrite = 1'b1;
                Extend = 1'b1;
                RegDst = 1'b1;
                ALUOp = 3'b000;
            end
            6'b000100: begin  // beq
                EN = 1'b1;
                Extend = 1'b1;
                PCSrc = (Zero == 1'b1) ? 2'b01 : 2'b00;
                RegDst = 1'b1;
                ALUOp = 3'b001;
            end
            6'b001000: begin  // addi
                EN = 1'b1;
                RegWrite = 1'b1;
                ALUSrc = 1'b1;
                Extend = 1'b1;
                RegDst = 1'b1;
                ALUOp = 3'b000;
            end
            6'b000010: begin  // j
                EN = 1'b1;
                PCSrc = 2'b10;
                RegDst = 1'b1;
            end
            6'b111111: begin  // halt
                EN = 1'b0;
            end
            default: begin
            end
        endcase
    end
endmodule
