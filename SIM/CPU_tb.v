`timescale 1ns / 1ps
module CPU_tb;
    reg         CLK;
    reg         RST;
    wire [31:0] CurIAddr;
    wire [31:0] NextIAddr;
    wire [ 4:0] rs;
    wire [ 4:0] rt;
    wire [31:0] ReadA;
    wire [31:0] ReadB;
    wire [31:0] ALU_result;
    wire [31:0] DataBus;
    top_CPU uut (
        .CLK       (CLK),
        .RST       (RST),
        .CurIAddr  (CurIAddr),
        .NextIAddr (NextIAddr),
        .rs        (rs),
        .rt        (rt),
        .ReadA     (ReadA),
        .ReadB     (ReadB),
        .ALU_result(ALU_result),
        .DataBus   (DataBus)
    );
    always #50 CLK = ~CLK;
    initial begin
        CLK = 1;
        RST = 0;
        #25;
        RST = 1;
        #5000;
        #100;
        $stop;
    end
endmodule
