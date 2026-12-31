//C v01 clk=2
module v01 #(parameter D = 4096, W = 1024, B = 4)(input clk, input [B-1:0] ce, we, input [B-1:0][$clog2(D)-1:0] a, input [W/8-1:0] be, input [W-1:0] d, output logic [B-1:0][W-1:0] q);
  for (genvar b = 0; b < B; b++) begin : g logic [W-1:0] m [D]; logic [W-1:0] r; always_ff @(posedge clk) if (ce[b]) begin if (we[b]) begin for (int i = 0; i < W/8; i++) if (be[i]) m[a[b]][i*8 +: 8] <= d[i*8 +: 8]; end else r <= m[a[b]]; end always_ff @(posedge clk) q[b] <= r; end
endmodule
