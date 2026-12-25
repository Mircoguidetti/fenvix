// q_1, q__1, q__v0 next to q, written with <= in pieces by many processes, = and <= on different registers
module x2(input clk, input [7:0] d, input [1:0] k, input h, output logic [7:0] q, q_1, q_1_2, q__v0, output logic [7:0] o);
  logic [7:0] m [4], m_1 [4], m__v0 [4]; logic [7:0] n, n_1;
  always_ff @(posedge clk) begin q[3:0] <= d[3:0]; q_1 <= q; if (h) q_1_2[k] <= q[k]; q__v0 <= q_1; end
  always_ff @(posedge clk) begin q[7:4] <= q_1[3:0]; m[k] <= d; m[~k] <= q; m_1[k][3:0] <= m[0][7:4]; end
  always_ff @(posedge clk) if (h) begin m__v0[k] <= m_1[k]; m_1[k][7:4] <= d[3:0]; end
  always_ff @(posedge clk) n = d ^ q; always_ff @(posedge clk) n_1 = n + 1; always_ff @(posedge clk) o <= n ^ n_1 ^ m__v0[k];
endmodule
