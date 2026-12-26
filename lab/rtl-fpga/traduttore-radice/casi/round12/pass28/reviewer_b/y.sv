//C clk=2@0 rst
module t_119(input clk, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [39:0] o_ln2v);
logic [0:0] wh1m [3:7]; logic [0:0] wh1t [3:7]; always_ff @(posedge clk or posedge rst) if (rst) wh1m <= '{4: 1'(c), 5: 1'(b), default: '0}; else if (c[3]) wh1m <= '{4: 1'(b), 5: 1'((a[14:5] ^ $signed(-('1)))), default: 1'(((en ? a : c) & (('1 + a) % 5)))}; else if (a[10]) wh1m[3 + 32'(b) % 5] <= (f ? 4'(b) : ~(1'(c))); else if ((^a)) wh1m <= wh1t;
always_comb begin wh1t = '{4: 1'((f ? a[12:12] : -(a))), 5: 1'({8'({8'((203 & '0)), (f ^ en)}), ((a ^ c) == 4'd5)}), default: '0};  wh1t[3 + 32'(b) % 5] = b[6:6]; end wire [0:0] wh1y = wh1t[3 + 32'(((b >> 3) & ((~|b) ? {4'(1), f} : {4'(b), f}))) % 5], wh1z = wh1m[3 + 32'(-((b + $signed(5'd21)))) % 5], wh1l = wh1m[$left(wh1m)] ^ wh1t[$right(wh1t)];
logic [39:0] ln2v;
wire [5:0] ln2x0 = ({6'(9'(c)), f} + c[3:2]);
wire [5:0] ln2x1 = 6'((c + $unsigned({6'(wh1z), f})));
always_comb begin ln2v[30:26] = 5'(-(((5'd25 >> 1) & c))); for (int j = 26; j < 31; j++) if (j == ln2x1) ln2v[j] = f; end
wire [5:0] ln2x2 = 6'({6'((a ^ (f ? wh1l : a))), f});
always_comb begin ln2v[39:31] = (9'd50 >> 1); if (ln2x2 > 39) begin end else if (ln2x2 >= 31) ln2v[ln2x2] = (-10 >= ((en && f) ? 2'(a) : (wh1l >>> c[1:0]))); end
assign o_ln2v = ln2v;
endmodule