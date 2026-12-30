module top (input logic clk, input logic [3:0][1:0] p, q, input logic [3:0][4:0] w, input logic [3:0] v, output logic [3:0][3:0][2:0] g);
  for (genvar k = 0; k < 4; k++) always_ff @(posedge clk) if (v[k]) g[2'(p[k] + q[k])][k] <= w[k][2:0];
endmodule
