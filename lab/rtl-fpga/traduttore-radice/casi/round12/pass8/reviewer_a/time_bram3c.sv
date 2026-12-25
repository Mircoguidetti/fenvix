module bram3c(input clk, input [3:0] a, b, input [2:0] we, input [23:0] d, output logic [23:0] q); logic [15:0][23:0] m;
 for (genvar g=0; g<3; g++) always_ff @(posedge clk) if (we[g]) m[a][g*8 +: 8] <= d[g*8 +: 8]; assign q = m[b]; endmodule
