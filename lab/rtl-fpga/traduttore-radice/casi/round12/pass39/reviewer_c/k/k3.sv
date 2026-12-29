module k3(input clk, input [3:0] a, output logic [7:0] q); sram_16x8 u(.clk,.a,.q); endmodule
