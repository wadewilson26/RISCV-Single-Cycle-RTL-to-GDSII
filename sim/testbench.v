`timescale 1ns / 1ps

module testbench ();
    reg         clk;
    reg         reset;
    wire [31:0] WriteData;
    wire [31:0] DataAdr;
    wire        MemWrite;

    top dut (
        .clk       (clk),
        .reset     (reset),
        .WriteData (WriteData),
        .DataAdr   (DataAdr),
        .MemWrite  (MemWrite)
    );

    initial begin
        reset <= 1'b1;
        #22;
        reset <= 1'b0;
    end

    always begin
        clk <= 1'b1;
        #5;
        clk <= 1'b0;
        #5;
    end

    always @(negedge clk) begin
        if (MemWrite) begin
            if ((DataAdr === 32'd100) && (WriteData === 32'd25)) begin
                $display("==================================================");
                $display("NO ERRORS: Simulation succeeded (Mem[100] = 25)");
                $display("==================================================");
                $stop;
            end else if (DataAdr !== 32'd96) begin
                $display("==================================================");
                $display("Simulation failed: DataAdr = %d, WriteData = %d", DataAdr, WriteData);
                $display("==================================================");
                $stop;
            end
        end
    end
endmodule
