module q3 #(parameter N = 4) (input logic clk, rst, input logic [N-1:0] en, input logic [N-1:0][7:0] d, output logic [N-1:0][7:0] q, output logic [7:0] mx, output logic [N-1:0] e);
  logic [N-1:0] g; logic [N-1:0] l;
  for (genvar i = 0; i < N; i++) begin always_latch if (!clk) l[i] <= en[i]; assign g[i] = clk & l[i]; always_ff @(posedge g[i] or posedge rst) if (rst) q[i] <= '0; else q[i] <= d[i] + (i > 0 ? q[(i > 0) ? i-1 : 0] : 8'd0); end
  always_comb begin mx = q[0]; e = '0; for (int i = 1; i < N; i++) if (q[i] > mx) mx = q[i]; for (int i = 0; i < N; i++) e[i] = q[i] == mx; end
endmodule
