// skew registers: every row has its own length
module dly #(D=1, W=16)(input logic clk, en, input logic [W-1:0] d, output logic [W-1:0] q); if (D == 0) assign q = d; else begin logic [W-1:0] r [D]; always_ff @(posedge clk) if (en) begin r[0] <= d; for (int i = 1; i < D; i++) r[i] <= r[i-1]; end assign q = r[D-1]; end endmodule
module t #(N=192, W=16)(input logic clk, en, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, z); for (genvar i = 0; i < N; i++) begin dly #(i, W) a(clk, en, d[i], q[i]); dly #(N-1-i, W) b(clk, en, q[i], z[i]); end endmodule
