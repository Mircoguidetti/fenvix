module n6(input clk, rst, input [2:0] i, k, input [3:0] a, b, input en, output logic [7:0][1:0][3:0] q, output logic [3:0] o);
  always_ff @(posedge clk or negedge rst) if (!rst) for (int x = 0; x < 8; x++) q[x][0] <= '0; else if (en) q[i][0] <= a;
  always_ff @(posedge clk or negedge rst) if (!rst) for (int x = 0; x < 8; x++) q[x][1] <= 4'(x); else q[k][1] <= b ^ q[i][0];
  assign o = q[a[2:0]][en];
endmodule
