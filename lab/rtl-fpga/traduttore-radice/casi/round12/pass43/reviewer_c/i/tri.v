// internal tristate bus, wired signals, supply nets, strength, casex decode, tasks with outputs, disable, named blocks, repeat/while
module bufz (inout [7:0] pad, input [7:0] o, input oe, output [7:0] i); assign pad = oe ? o : 8'hzz; assign i = pad; endmodule
module tri_top (input clk, rst, input [2:0] src, input [7:0] a, b, c, input [31:0] w, output [7:0] y, output reg [5:0] first, output reg [5:0] ones, output reg [7:0] gray, output reg [15:0] bcd, output par);
 tri [7:0] bus; supply0 gnd; supply1 vdd; wire [7:0] i0, i1, i2;
 bufz u0 (bus, a, src == 0, i0); bufz u1 (bus, b, src == 1, i1); bufz u2 (bus, c, src > 1, i2);
 reg [7:0] r; always @(posedge clk) if (rst) r <= {8{gnd}}; else r <= i0 & {8{vdd}}; assign y = r ^ i2;
 task find_first; input [31:0] v; output [5:0] n; integer k; begin : body n = 32; for (k = 0; k < 32; k = k + 1) if (v[k]) begin n = k; disable body; end end endtask
 task cnt1(input [31:0] v, output [5:0] n); integer k; begin n = 0; k = 0; repeat (32) begin n = n + v[k]; k = k + 1; end end endtask
 always @(w) begin find_first(w, first); cnt1(w, ones); end
 always @* begin : b2bcd integer i; reg [19:0] s; s = {12'b0, w[7:0]}; for (i = 0; i < 8; i = i + 1) begin if (s[11:8] > 4) s[11:8] = s[11:8] + 3; if (s[15:12] > 4) s[15:12] = s[15:12] + 3; s = s << 1; end bcd = {4'b0, s[19:8]}; end
 always @(posedge clk or posedge rst) begin : g reg [7:0] t; if (rst) begin gray <= 0; t = 0; end else begin t = t + 1; gray <= t ^ (t >> 1); end end
 xor (par, w[0], w[1], w[2], w[3]);
endmodule
