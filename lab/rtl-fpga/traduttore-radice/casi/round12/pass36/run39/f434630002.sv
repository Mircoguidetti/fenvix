//C clk=2@0 rst
module case_434630002(input clk, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [32:0] o_wh1y, output [32:0] o_wh1z, output [32:0] o_wh1l, output [99:0] o_pa2q, output [15:0] o_pa2y, output [32:0] o_pa3q, output [3:0] o_pa3y, output [32:0] o_wh4y, output [32:0] o_wh4z, output [32:0] o_wh4l);
logic [32:0] wh1m [1:16]; logic [32:0] wh1t [1:16]; always_ff @(posedge clk or posedge rst) if (rst) wh1m <= '{default: '0}; else if (en) wh1m <= '{1: 33'(a[9:5]), default: 33'({8'(b), a[7]})}; else if ((en ^ !f)) wh1m[1 + 32'((~((c >> 1)) & -((c * b)))) % 16] <= c[1:1]; else if (f) wh1m <= wh1t;
always_comb begin wh1t = '{1: 33'((en ? a : 11'(c))), default: 33'((($signed(c) * b) + 6'(c)))}; if (en) wh1t = '{default: '1}; wh1t[1 + 32'(4'd9) % 16] = 33'(36'(b)); end wire [32:0] wh1y = wh1t[1 + 32'(a[12:11]) % 16], wh1z = wh1m[1 + 32'(c[3:2]) % 16], wh1l = wh1m[$left(wh1m)] ^ wh1t[$right(wh1t)];
logic [99:0] pa2q; logic [6:0] pa2p; logic [15:0] pa2y; assign pa2p = (wh1y[31:30] | (wh1l[31:31] << c[1:0])); always_ff @(posedge clk) if (rst) pa2q <= '0; else if (!(pa2p > 84)) pa2q[pa2p +: 16] <= 16'(~(c)); else pa2q <= {pa2q[98:0], f};
always_comb begin pa2y = 16'(c); if (!(pa2p > 84)) pa2y = pa2q[pa2p +: 16]; end
logic [32:0] pa3q; logic [5:0] pa3p; logic [3:0] pa3y; assign pa3p = 6'(pa2y); always_ff @(posedge clk) if (rst) pa3q <= '0; else if (32'(pa3p) + 4 <= 33) pa3q[pa3p +: 4] <= (7'(pa2q) - $unsigned((-19 | '1))); else pa3q <= {pa3q[31:0], en};
always_comb begin pa3y = (en ? (f ? (en ? '0 : pa2q) : (a | '0)) : '1); if (32'(pa3p) + 4 <= 33) pa3y = pa3q[pa3p +: 4]; end
logic [32:0] wh4m [4:1]; logic [32:0] wh4t [4:1]; always_ff @(posedge clk or posedge rst) if (rst) wh4m <= '{default: '1}; else if (f) wh4m <= '{default: '1}; else if (f) wh4m[1 + 32'(2'(pa2q)) % 4] <= 36'(pa2y); else if (en) wh4m <= wh4t;
always_comb begin wh4t = wh4m; if (((pa3q != (pa3q * wh1z)) ^ en)) wh4t = '{default: '1}; wh4t[1 + 32'(a) % 4] = 33'((pa2y ^ ((wh1l >>> 2) | pa2q))); end wire [32:0] wh4y = wh4t[1 + 32'(b) % 4], wh4z = wh4m[1 + 32'(5'sd3) % 4], wh4l = wh4m[$left(wh4m)] ^ wh4t[$right(wh4t)];
assign o_wh1y = wh1y;
assign o_wh1z = wh1z;
assign o_wh1l = wh1l;
assign o_pa2q = pa2q;
assign o_pa2y = pa2y;
assign o_pa3q = pa3q;
assign o_pa3y = pa3y;
assign o_wh4y = wh4y;
assign o_wh4z = wh4z;
assign o_wh4l = wh4l;
endmodule
