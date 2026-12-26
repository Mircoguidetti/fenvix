//C clk=2@0 rst
module t_1059(input clk, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [7:0] o_lr1q, output [7:0] o_lr1d, output [3:0] o_lr1cg, output [7:0] o_bm2q, output [7:0] o_bm2r);
logic [7:0] lr1m [4]; logic [7:0] lr1d; logic [3:0] lr1we, lr1cg; logic [1:0] lr1a; assign lr1a = 2'((c & (2'(b) * 2'(c)))); always_ff @(posedge clk) lr1d <= 8'(c); for (genvar g = 0; g < 4; g++) begin : lr1g logic en_l; always_latch if (!clk) en_l = (|b) && lr1a == g; wire gck = clk & en_l; always_latch if (gck) lr1m[g] = lr1d; assign lr1cg[g] = en_l; end
wire [7:0] lr1q = lr1m[2'($unsigned(2'(b)))];
logic [1:0][3:0] bm2m [15:0]; logic [3:0] bm2a, bm2b; logic [7:0] bm2q, bm2r; logic [1:0] bm2s; assign bm2a = {4'({4'(b[5:5]), (^lr1q)}), f}; assign bm2b = ($signed((c + '1)) & {4'(lr1q), f}); assign bm2s = 2'(5'(a)); wire [1:0][3:0] bm2d = $unsigned((c << 3));
always_ff @(posedge clk) if (lr1q[4]) begin for (int j = 0; j < 2; j++) if (bm2s[j]) bm2m[bm2a][j] <= bm2d[j]; bm2q <= bm2m[bm2a] ^ bm2d; end
always_ff @(posedge clk) begin bm2r <= bm2m[bm2b]; if (bm2a == bm2b) bm2r <= bm2d; end
assign o_lr1q = lr1q;
assign o_lr1d = lr1d;
assign o_lr1cg = lr1cg;
assign o_bm2q = bm2q;
assign o_bm2r = bm2r;
endmodule
