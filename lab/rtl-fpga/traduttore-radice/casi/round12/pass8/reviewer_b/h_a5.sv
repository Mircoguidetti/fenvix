module t(input clk, input [1:0] i, input [3:0] we, input [31:0] d, output logic [3:0][3:0][7:0] m, output logic [7:0] x);
 for (genvar b=0;b<4;b++) always_ff @(posedge clk) if (we[b]) m[i][b] <= d[b*8+:8];
 always_comb x = m[i][we[1:0]];
endmodule
