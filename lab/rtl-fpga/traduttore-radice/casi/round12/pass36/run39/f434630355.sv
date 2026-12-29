//C clk=2@0 rst
module case_434630355(input clk, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [99:0] o_pa1q, output [3:0] o_pa1y, output [3:0] o_w22y, output [3:0] o_w22z, output [71:0] o_ln3v, output [0:0] o_wh4y, output [0:0] o_wh4z, output [0:0] o_wh4l);
logic [99:0] pa1q; logic [7:0] pa1p; logic [3:0] pa1y; assign pa1p = 6'(c); always_ff @(posedge clk or posedge rst) if (rst) pa1q <= '0; else if (pa1p < 97 && (|c)) pa1q[pa1p +: 4] <= 4'((c[1] ? 7'(b) : ($signed(a) | (4'sd0 >> 2)))); else pa1q <= {pa1q[98:0], (a == a)};
always_comb begin pa1y = 4'(~(((c + c) >>> 2))); if (pa1p < 97 && (|c)) pa1y = pa1q[pa1p +: 4]; end
logic [3:0] w22m [3:0][1:0]; always_ff @(posedge clk) if (rst) w22m <= '{'{default: 4'(6'sd10)}, '{0: 4'((en ? ($unsigned(pa1q) - a) : 9'(b))), default: 4'($signed($unsigned(c)))}, '{default: 4'({6'($unsigned(pa1y)), ((pa1q == pa1q) && (|a))})}, '{1: 4'(pa1y), default: 4'(~(((-6 ^ c) >>> 1)))}}; else begin if (en) w22m <= '{'{4'(6'(pa1q)), 4'($unsigned(((pa1y <= pa1q) ? pa1q : $unsigned('1))))}, '{1: 4'(pa1q), default: 4'(b)}, '{1: 4'($unsigned(((a - 6'd3) - pa1q[94:89]))), default: 4'((6'd34 << 3))}, '{default: 4'(pa1y[3:3])}}; if ((((f || !f) ^ en) || ((en || f) ^ !(~^a)))) w22m[3] <= w22m[3]; if (c[2]) w22m[32'(~($signed(b))) % 4][32'($unsigned((('1 >>> 3) & b))) % 2] <= 4'(~(pa1q[25:22])); end
wire [3:0] w22y = w22m[32'($signed(((a << c) - (b * pa1q)))) % 4][32'($signed(((a * pa1q) << 3))) % 2], w22z = w22m[0][1] ^ w22m[3][0];
logic [71:0] ln3v;
wire [6:0] ln3x0 = 7'({7'(w22y), en});
always_ff @(posedge clk or posedge rst) if (rst) begin for (int j = 0; j < 1; j++) ln3v[j] <= 0; end else case (ln3x0) 0: ln3v[ln3x0] <= f; default: ; endcase
wire [6:0] ln3x1 = 7'(5'(pa1y));
always_ff @(posedge clk or posedge rst) if (rst) begin for (int j = 1; j < 56; j++) ln3v[j] <= 0; end else for (int j = 1; j < 56; j++) if (j == ln3x1) ln3v[j] <= (pa1q > 4'(c));
wire [6:0] ln3x2 = 7'((b ^ (('1 >= w22y) ? a : (c | 7'd3))));
always_ff @(posedge clk or posedge rst) if (rst) begin ln3v[71:56] <= 16'(b); end else if (ln3x2 > 71) begin end else if (ln3x2 >= 56) ln3v[ln3x2] <= w22z[2];
logic [0:0] wh4m [2:1]; logic [0:0] wh4t [2:1]; always_ff @(posedge clk) if (rst) wh4m <= '{1'(w22y[3:3] + 0), 1'($unsigned((w22y >> c)) + 1)}; else if ((pa1q > w22z)) wh4m <= '{1'(w22y + 0), 1'(((-19 & c) * ((pa1q ^ w22y) ^ 7'(ln3v))) + 1)}; else if (a[6]) wh4m[1 + 32'(ln3v) % 2] <= 1'($signed(w22y)); else if (c[1]) wh4m <= wh4t;
always_comb begin wh4t = wh4m; if (((pa1q | (w22y >> c[1:0])) >= pa1q[7:4])) wh4t = '{default: 1'((((w22z ^ ln3v) + (c * pa1y)) << 1))}; wh4t[1 + 32'({4'(4'd12), b[4]}) % 2] = 1'(~(-($signed(pa1y)))); end wire [0:0] wh4y = wh4t[1 + 32'(4'(b)) % 2], wh4z = wh4m[1 + 32'($unsigned($unsigned(pa1y))) % 2], wh4l = wh4m[$left(wh4m)] ^ wh4t[$right(wh4t)];
assign o_pa1q = pa1q;
assign o_pa1y = pa1y;
assign o_w22y = w22y;
assign o_w22z = w22z;
assign o_ln3v = ln3v;
assign o_wh4y = wh4y;
assign o_wh4z = wh4z;
assign o_wh4l = wh4l;
endmodule
