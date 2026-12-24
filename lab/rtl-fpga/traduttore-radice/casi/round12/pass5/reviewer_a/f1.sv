module f1(input clk, input [3:0] be, input we, input [1:0] bank, input [3:0] a, input [31:0] d, output logic [31:0] q);
  logic [31:0] m [4][16];
  for (genvar b=0;b<4;b++) for (genvar k=0;k<4;k++) always_ff @(posedge clk) if (we && bank == b && be[k]) m[b][a][k*8 +: 8] <= d[k*8 +: 8];
  always_ff @(posedge clk) q <= m[bank][a];
endmodule
