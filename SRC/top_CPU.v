`timescale 1ns / 1ps
module top_CPU (
    input         CLK,
    input         RST,
    output [31:0] CurIAddr,
    output [31:0] NextIAddr,
    output [ 4:0] rs,
    output [ 4:0] rt,
    output [31:0] ReadA,
    output [31:0] ReadB,
    output [31:0] ALU_result,
    output [31:0] DataBus
);
    wire [ 5:0] opcode;
    wire [ 5:0] funct;
    wire [ 4:0] rd;
    wire [15:0] immediate;
    wire [31:0] bincode;
    wire [31:0] extended;
    wire RegDst, RegWrite, ALUSrc, MemRead, MemWrite, Mem2Reg, Extend;
    wire [1:0] PCSrc;
    wire [2:0] ALUOp;
    wire ALU_zero, ALU_sign, EN;
    wire [27:0] Ex26_28;
    wire [31:0] Ex32_32;
    wire [ 4:0] WriteReg;
    wire [31:0] WriteData;
    wire [31:0] ALU_inB;
    wire [31:0] DataOut;
    wire [31:0] NextAddrDir, NextAddrBeq, NextAddrJp;
    assign opcode = bincode[31:26];
    assign rs = bincode[25:21];
    assign rt = bincode[20:16];
    assign rd = bincode[15:11];
    assign funct = bincode[5:0];
    assign immediate = bincode[15:0];
    assign DataBus = WriteData;
    ControlUnit ControlUnit (
        .Opcode  (opcode),
        .Funct   (funct),
        .Zero    (ALU_zero),
        .Sign    (ALU_sign),
        .EN      (EN),
        .RegDst  (RegDst),
        .RegWrite(RegWrite),
        .ALUSrc  (ALUSrc),
        .MemRead (MemRead),
        .MemWrite(MemWrite),
        .Mem2Reg (Mem2Reg),
        .Extend  (Extend),
        .PCSrc   (PCSrc),
        .ALUOp   (ALUOp)
    );
    PC PC (
        .CLK     (CLK),
        .RST     (RST),
        .EN      (EN),
        .NextAddr(NextIAddr),
        .CurAddr (CurIAddr)
    );
    PCAdderDir PCAdderDir (
        .CurAddr    (CurIAddr),
        .NextAddrDir(NextAddrDir)
    );
    DualConcatenator DualConcatenator (
        .Addr28     (Ex26_28),
        .NextAddrDir(NextAddrDir),
        .NextAddrJp (NextAddrJp)
    );
    PCAdderBeq PCAdderBeq (
        .NextAddrDir(NextAddrDir),
        .EX32_2     (Ex32_32),
        .NextAddrBeq(NextAddrBeq)
    );
    MUX4_32b MUX4_32b (
        .choice(PCSrc),
        .in00  (NextAddrDir),
        .in01  (NextAddrBeq),
        .in10  (NextAddrJp),
        .in11  (CurIAddr),
        .out   (NextIAddr)
    );
    InstructionMemory InstructionMemory (
        .InstAddr(CurIAddr),
        .InstCode(bincode)
    );
    BarrelShifterA BarrelShifterA (
        .Addr32(bincode),
        .Addr28(Ex26_28)
    );
    Extender Extender (
        .Extend(Extend),
        .CurI  (immediate),
        .ExRes (extended)
    );
    BarrelShifterE BarrelShifterE (
        .Ex32  (extended),
        .EX32_2(Ex32_32)
    );
    MUX2_5b MUX2_5b (
        .choice(RegDst),
        .in0   (rd),
        .in1   (rt),
        .out   (WriteReg)
    );
    RegisterFile RegisterFile (
        .CLK      (CLK),
        .RST      (RST),
        .Wn       (RegWrite),
        .ReadRs   (rs),
        .ReadRt   (rt),
        .ReadDT   (WriteReg),
        .WriteData(WriteData),
        .ReadA    (ReadA),
        .ReadB    (ReadB)
    );
    MUX2_32b_ALU MUX2_32b_ALU (
        .choice(ALUSrc),
        .in0   (ReadB),
        .in1   (extended),
        .out   (ALU_inB)
    );
    ALU ALU (
        .ALUOp (ALUOp),
        .A     (ReadA),
        .B     (ALU_inB),
        .Result(ALU_result),
        .Zero  (ALU_zero),
        .Sign  (ALU_sign)
    );
    DataMemory DataMemory (
        .CLK   (CLK),
        .RD    (MemRead),
        .WR    (MemWrite),
        .Addr  (ALU_result),
        .MemIn (ReadB),
        .MemOut(DataOut)
    );
    MUX2_32b_MEM MUX2_32b_MEM (
        .choice(Mem2Reg),
        .in0   (ALU_result),
        .in1   (DataOut),
        .out   (WriteData)
    );
endmodule
