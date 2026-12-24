module e2(input clk, input [2:0] i, j, input [7:0] a, b, input en, output logic [7:0][1:0][3:0] q, output logic [3:0] o);
  always_ff @(posedge clk) if (en) q[i][0] = a[3:0];
  always_ff @(posedge clk) q[j][1] = b[3:0];
  always_ff @(posedge clk) o <= q[i][1] ^ q[j][0];
endmodule
