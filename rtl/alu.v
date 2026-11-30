`timescale 1ns / 1ps

module alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  ALUControl,
    output reg  [31:0] ALUResult,
    output wire        Zero
);
    always @(*) begin
        case (ALUControl)
            3'b000:  ALUResult = a + b;                                     // add
            3'b001:  ALUResult = a - b;                                     // sub
            3'b010:  ALUResult = a & b;                                     // and
            3'b011:  ALUResult = a | b;                                     // or
            3'b101:  ALUResult = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // slt
            default: ALUResult = 32'd0;
        endcase
    end

    assign Zero = (ALUResult == 32'd0);
endmodule
