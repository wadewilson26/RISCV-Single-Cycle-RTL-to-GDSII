`timescale 1ns / 1ps

module imem (
    input  wire [31:0] a,
    output wire [31:0] rd
);
    reg [31:0] RAM [63:0];

    initial begin
        $readmemh("riscvtest.txt", RAM);
    end

    assign rd = RAM[a[31:2]]; // word aligned
endmodule
