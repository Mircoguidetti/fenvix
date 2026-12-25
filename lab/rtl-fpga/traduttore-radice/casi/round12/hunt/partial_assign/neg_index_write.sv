module neg_index_write(input clk, input [2:0] i, input d, input [3:0] e, output logic [5:2] q, output logic [0:5] r, output logic [-1:4] s);
  always_ff @(posedge clk) begin if (i >= 2 && i <= 5) q[i] <= d; if (i < 5) r[i] <= d; if (i < 4) s[i] <= e[0]; r[1:3] <= e[2:0]; end
endmodule
