module n5(input clk, input [2:0] i, k, input [3:0] a, b, input en, output logic [4:0][1:0][3:0] q, output logic [3:0] o);
  always_ff @(posedge clk) begin if (en) q[i][0] = a; if (a[0]) q[k][0][1] = b[0]; end
  always_ff @(posedge clk) begin q[k][1] = b; o = q[i][0] ^ q[k][1]; end
endmodule
