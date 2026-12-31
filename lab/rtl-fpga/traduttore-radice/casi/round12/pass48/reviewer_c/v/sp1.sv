module t #(parameter N = 40, W = 16) (input logic clk, rst, input logic [N/2-1:0] c, v, input logic [1:0] off, input logic [2:0] f, input logic [N/2-1:0][W-1:0] d, output logic [N*W-1:0] o, p, q, r);
  always_ff @(posedge clk) begin
    for (int k = 0; k < N/2; k++) begin if (rst) o[2*k*W +: 2*W] <= '0; if (v[k]) o[(2*k + 32'(c[k]))*W +: W] <= d[k]; if (!c[k] && v[k]) o[2*k*W + 4 +: 8] <= 8'hA5; end
    for (int k = 0; k < N/2; k++) if (v[k]) p[(k + 32'(off))*W +: W] <= d[k] ^ p[k*W +: W];
    for (int k = 0; k < N/2; k++) if (k > 32'(off)) q[(2*k+1)*W + 32'(f)*2 -: W] <= d[k];
  end
  always_comb begin r = {N{16'h1234}}; for (int k = 0; k < N/2; k++) begin r[(2*k + 32'(c[k]))*W +: W] = d[k]; if (v[k]) r[(2*k)*W + 32'(f[1:0])*8 +: 8] = r[(2*k)*W + 32'(f[2:1])*8 +: 8] + 8'd1; end end
endmodule
