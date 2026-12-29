module icg(input logic clk, en, te, output logic gclk); logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l; endmodule
module icg_bank #(parameter N=8, W=16)(input logic clk, rst_n, te, input logic [N-1:0] en, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [W+2:0] s);
  logic [N-1:0] g; for (genvar i=0;i<N;i++) begin icg u(clk, en[i], te, g[i]); always_ff @(posedge g[i] or negedge rst_n) if (!rst_n) q[i] <= '0; else q[i] <= q[i] + d[i]; end
  always_ff @(posedge clk) begin automatic logic [W+2:0] t = '0; foreach (q[i]) t += q[i]; s <= t; end
endmodule
