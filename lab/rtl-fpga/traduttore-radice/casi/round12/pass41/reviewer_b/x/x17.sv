module x17(input logic clk, input logic [7:0] a, output logic [7:0] y); nand #1 g[7:0](y, a, {8{clk}});
endmodule
