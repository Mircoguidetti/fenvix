//C t11 clk=2
module t11 #(parameter N = 32, B = 256)(input clk, rst_n, input [N-1:0] v, input [N-1:0][7:0] x, input rd, output logic [B-1:0][23:0] h, output logic [7:0] md, output logic [23:0] mx);
  logic [B-1:0][$clog2(N):0] c; always_comb begin c = '0; for (int l = 0; l < N; l++) if (v[l]) c[x[l]] += 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) h <= '0; else for (int b = 0; b < B; b++) h[b] <= rd ? 24'(c[b]) : h[b] + 24'(c[b]);
  always_comb begin mx = '0; md = '0; for (int b = 0; b < B; b++) if (h[b] > mx) begin mx = h[b]; md = 8'(b); end end
endmodule
