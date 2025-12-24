`timescale 1ns / 1ps
module RegisterFile (
    input         CLK,
    input         RST,
    input         Wn,
    input  [ 4:0] ReadRs,
    input  [ 4:0] ReadRt,
    input  [ 4:0] ReadDT,
    input  [31:0] WriteData,
    output [31:0] ReadA,
    output [31:0] ReadB
);
    reg     [31:0] file            [0:31];
    integer        tmp;
    wire    [ 4:0] zero = 5'b00000;
    assign ReadA = (ReadRs == zero) ? 32'b0 : file[ReadRs];
    assign ReadB = (ReadRt == zero) ? 32'b0 : file[ReadRt];
    always @(negedge CLK or negedge RST) begin
        if (RST == 0) begin
            for (tmp = 0; tmp <= 31; tmp = tmp + 1) begin
                file[tmp] <= 0;
            end
        end else if (ReadDT != zero && Wn == 1) begin
            file[ReadDT] <= WriteData;
        end
    end
endmodule
