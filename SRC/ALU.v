`timescale 1ns / 1ps
module ALU (
    input      [ 2:0] ALUOp,
    input      [31:0] A,
    input      [31:0] B,
    output reg [31:0] Result,
    output            Zero,
    output            Sign
);
    assign Zero = (Result == 0) ? 1 : 0;
    assign Sign = Result[31];
    always @(ALUOp or A or B) begin
        case (ALUOp)
            3'b000:  Result = A + B;
            3'b001:  Result = A - B;
            3'b010:  Result = A & B;
            3'b011:  Result = A | B;
            3'b100: begin
                if ((A[31] == B[31]) && (A < B)) Result = 1;
                else if (A[31] == 1 && B[31] == 0) Result = 1;
                else Result = 0;
            end
            default: Result = 0;
        endcase
    end
endmodule
