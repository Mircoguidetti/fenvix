//C clk=2@0 rst
module b_dp2 (input logic clk, input logic e = 1'b0, input logic [7:0] x = '1, input logic r = 1'b0, output logic [7:0] y); always_comb y = e ? x : ~x ^ {8{r}}; endmodule
module m_dp2 (input logic clk, input logic e = 1'b1, input logic [7:0] x = '1, output logic [7:0] y); b_dp2 u(.clk, .e, .r(1'b0), .y); endmodule
module case_404630025(input clk, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [71:0] o_ln1v, output [7:0] o_dp2y, output [7:0] o_dp2s, output [32:0] o_wh3y, output [32:0] o_wh3z, output [32:0] o_wh3l, output [7:0] o_ln4v, output [7:0] o_wh5y, output [7:0] o_wh5z, output [7:0] o_wh5l);
logic [71:0] ln1v;
wire [6:0] ln1x0 = 7'(10'(a));
always_ff @(posedge clk) if (rst) begin for (int j = 0; j < 6; j++) ln1v[j] <= 0; end else for (int j = 0; j < 6; j++) if (j == ln1x0) ln1v[j] <= c[3];
wire [6:0] ln1x1 = ~(-16);
always_ff @(posedge clk) if (rst) begin ln1v[43:6] <= b[3:2]; end else for (int j = 6; j < 44; j++) if (j == ln1x1) ln1v[j] <= (f || !(b > a[10:10]));
wire [6:0] ln1x2 = b;
always_ff @(posedge clk) if (rst) begin for (int j = 44; j < 72; j++) ln1v[j] <= 1; end else for (int j = 44; j < 72; j++) if (j == ln1x2) ln1v[j] <= f;
wire [7:0] dp2s = 8'((((en & f) && (f & !f)) ? $unsigned({8'(b), f}) : c)); wire dp2e = (($signed(a) % 3) > ((a + ln1v) | ('0 + b))); wire [7:0] dp2y; m_dp2 u_dp2(.clk(clk), .x(dp2s), .y(dp2y));
logic [32:0] wh3m [6:3]; logic [32:0] wh3t [6:3]; always_ff @(posedge clk) if (rst) wh3m <= '{4: 33'((($signed(c) ^ $unsigned(b)) - -(('1 | a)))), 6: 33'(($unsigned($signed('0)) * 8'd170)), default: '0}; else if (f) wh3m <= '{33'((~(4'd8) + '1) + 0), 33'($signed(dp2y) + 1), 33'(dp2y + 2), 33'(((dp2s | (en ? ln1v : '1)) >>> c) + 3)}; else if (ln1v[68]) wh3m[3 + 32'((dp2y - (ln1v[38] ? dp2s : b[3:2]))) % 4] <= c; else if (f) wh3m <= wh3t;
always_comb begin wh3t = wh3m; if ((~^ln1v)) wh3t = '{4: 33'((c | $signed((a + dp2y)))), 6: 33'((ln1v / 5)), default: 33'(ln1v)}; wh3t[3 + 32'(b) % 4] = (b[4:0] - -14); end wire [32:0] wh3y = wh3t[3 + 32'((dp2s[7] ? (dp2y & (dp2s >> 1)) : ((a ^ a) * (c - '0)))) % 4], wh3z = wh3m[3 + 32'(a) % 4], wh3l = wh3m[$left(wh3m)] ^ wh3t[$right(wh3t)];
logic [7:0] ln4v;
wire [3:0] ln4x0 = 4'(a);
always_comb begin ln4v[2:0] = 3'(a); for (int j = 0; j < 3; j++) if (j == ln4x0) ln4v[j] = en; end
wire [3:0] ln4x1 = 4'((wh3y[27] ? 2'(ln1v) : -(wh3l[28:26])));
always_comb begin ln4v[5:3] = ((|wh3l) ? $signed({3'(ln1v), en}) : ((en ? '0 : ln1v) | (dp2s & wh3z))); if (ln4x1 inside {[3:5]}) ln4v[ln4x1] = (wh3z[29:27] >= wh3y); end
wire [3:0] ln4x2 = 4'(wh3l[14:12]);
always_comb begin ln4v[7:6] = ('1 | {2'((en ? b : c)), dp2s[4]}); if (ln4x2 > 4'd5 && ln4x2 < 8) ln4v[ln4x2] = en; end
logic [7:0] wh5m [1:16]; logic [7:0] wh5t [1:16]; always_ff @(posedge clk or posedge rst) if (rst) wh5m <= '{16: 8'(6'(wh3l)), default: 8'(ln4v)}; else if (en) wh5m <= '{default: '1}; else if (ln1v[4]) wh5m[1 + 32'(a) % 16] <= 8'(ln4v); else if (({4'((wh3y / 8'sd7)), (&dp2s)} >= ((b ^ '1) << 3))) wh5m <= wh5t;
always_comb begin wh5t = '{default: '1};  wh5t[1 + 32'(4'd5) % 16] = (en ? (dp2y[3] ? (en ? wh3z : ln4v) : (f ? ln4v : ln1v)) : (f ? 8'(b) : {8'(dp2y), f})); end wire [7:0] wh5y = wh5t[1 + 32'({4'($signed(2'(ln4v))), f}) % 16], wh5z = wh5m[1 + 32'(($signed((en ? ln1v : b)) & (5'(ln4v) % 4))) % 16], wh5l = wh5m[$left(wh5m)] ^ wh5t[$right(wh5t)];
assign o_ln1v = ln1v;
assign o_dp2y = dp2y;
assign o_dp2s = dp2s;
assign o_wh3y = wh3y;
assign o_wh3z = wh3z;
assign o_wh3l = wh3l;
assign o_ln4v = ln4v;
assign o_wh5y = wh5y;
assign o_wh5z = wh5z;
assign o_wh5l = wh5l;
endmodule
