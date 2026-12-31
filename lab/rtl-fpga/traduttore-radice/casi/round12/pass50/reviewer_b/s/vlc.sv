module vlc #(parameter N=SIZE, B=N*12)(input logic clk, rst_n, v, input logic [N-1:0][11:0] c, input logic [N-1:0][3:0] l, output logic [B-1:0] q, output logic [$clog2(B):0] n);
  logic [B-1:0] t; logic [$clog2(B):0] p; always_comb begin t = '0; p = '0; for (int i = 0; i < N; i++) begin for (int k = 0; k < 12; k++) if (k < l[i]) t[p + k] = c[i][k]; p = p + (l[i] > 12 ? 12 : l[i]); end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '0; n <= '0; end else if (v) begin q <= t; n <= p; end
endmodule
