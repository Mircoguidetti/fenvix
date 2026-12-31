//C t21 clk=2
module t21 #(parameter N = 512)(input clk, rst_n, input w, input [$clog2(N)-1:0] a, input [31:0] d, input [3:0] s, output logic [31:0] q, input [N-1:0] hv, input [31:0] hd, output logic [N-1:0][31:0] all, output logic [N-1:0] ch);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < N; i++) all[i] <= 32'(i * 3); ch <= '0; end else begin ch <= '0;
    for (int i = 0; i < N; i++) if (hv[i]) begin all[i] <= hd; ch[i] <= 1; end else if (w && a == i) begin for (int b = 0; b < 4; b++) if (s[b]) all[i][8*b +: 8] <= d[8*b +: 8]; ch[i] <= |s; end end
  always_ff @(posedge clk) q <= all[a];
endmodule
