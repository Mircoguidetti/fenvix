// histogram with N bins, 8 updates per cycle, with hazards solved in a loop
module t(input clk, rst, input [7:0] v, input [7:0][$clog2(@N)-1:0] b, input [$clog2(@N)-1:0] ra, output logic [15:0] q);
 localparam N = @N; logic [15:0] h [N], n [N];
 always_comb begin n = h; for (int i = 0; i < 8; i++) if (v[i]) n[b[i]] = n[b[i]] + 1'b1; end
 always_ff @(posedge clk) if (rst) h <= '{default: 0}; else h <= n; assign q = h[ra];
endmodule
