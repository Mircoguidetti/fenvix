//// disp1
module disp1(input clk, input [3:0] d, output reg [3:0] q, output [7:0] c); reg [7:0] cnt; function [3:0] f(input [3:0] x); /* verilator no_inline_task */ begin cnt = cnt + 1; f = x + cnt[3:0]; end endfunction always @(posedge clk) begin $display("%d", f(d)); q <= d; end assign c = cnt; endmodule
//// disp2
module disp2(input clk, input [3:0] d, output reg [3:0] q, output [7:0] c); int cnt; always @(posedge clk) begin $display("%d", cnt++); q <= d; end assign c = cnt; endmodule
//// disp3
module disp3(input clk, input [3:0] d, output reg [3:0] q, output [7:0] c); reg [7:0] cnt; function [3:0] f(input [3:0] x); begin cnt = cnt + 1; f = x + cnt[3:0]; end endfunction always @(posedge clk) begin if (d[0] && f(d) > 3) $write("x"); q <= d[1] ? f(d) : 0; end assign c = cnt; endmodule
//// force1
module force1(input clk, input f, input [3:0] d, output [3:0] o); reg [3:0] q; wire [3:0] w; assign w = q ^ 4'h3; always @(posedge clk) q <= q + d; always @(posedge clk) if (f) force w = 4'h9; else release w; assign o = w; endmodule
//// dlyintra
module dlyintra(input clk, input [3:0] d, output reg [3:0] q, r); always @(posedge clk) begin q <= #1 d; r = #2 q; end endmodule
//// dlyev
module dlyev(input clk, clk2, input [3:0] d, output reg [3:0] q); always @(posedge clk) q <= @(posedge clk2) d; endmodule
//// autovar
module autovar(input clk, input en, input [3:0] d, output reg [3:0] q); always_ff @(posedge clk) begin automatic logic [3:0] t; if (en) t = d; q <= t; end endmodule
//// autovar2
module autovar2(input clk, input en, input [3:0] d, output reg [3:0] q); always_comb begin automatic logic [3:0] t; if (en) t = d; q = t + 1; end endmodule
//// statvar
module statvar(input clk, input en, input [3:0] d, output reg [3:0] q); always_ff @(posedge clk) begin static logic [3:0] t = 5; if (en) t = d; q <= t; t = t + 1; end endmodule
//// slices
module slices(input clk, input [3:0] d, input s, output [3:0] o [0:1]); logic [3:0] a [0:3], b [0:3]; always_ff @(posedge clk) begin b[0:1] <= a[2:3]; b[2:3] <= '{d, d+1}; end always_comb begin a = b; a[0] = d; end assign o = s ? a[0:1] : b[2:3]; endmodule
//// arrcmp
module arrcmp(input clk, input [3:0] d, input s, output o); logic [3:0] a [0:1], b [0:1]; always_ff @(posedge clk) begin if (s) a <= '{d, d^1}; b <= a; end assign o = a == b; endmodule
//// cbits
module cbits(input [7:0] d, output [3:0] a, b, c, output e, f, g); assign a = $countbits(d, '1); assign b = $countbits(d, '0); assign c = $countbits(d,'0,'1); assign e = d inside {[3:7], 8'b1??1_0000, 200}; assign f = $onehot0(d) ^ $onehot(d); assign g = $isunknown(d); endmodule
//// clkblk
module clkblk(input clk, input [3:0] d, output reg [3:0] q); default clocking cb @(posedge clk); input d; endclocking always @(posedge clk) q <= cb.d; endmodule
//// xmr
module sub(input clk, input [3:0] d); reg [3:0] h; always @(posedge clk) h <= d; endmodule
module xmr(input clk, input [3:0] d, output [3:0] o, input w); sub u(clk, d); assign o = u.h + 1; always @(posedge clk) if (w) u.h <= 4'hf; endmodule
//// pkgvar
package pk; logic [3:0] g; endpackage
module pkgvar(input clk, input [3:0] d, output [3:0] o); always @(posedge clk) pk::g <= pk::g + d; assign o = pk::g; endmodule
//// bindm
module mon(input clk, input [3:0] x, output reg [3:0] y); always @(posedge clk) y <= x; endmodule
module bindm(input clk, input [3:0] d, output [3:0] o); reg [3:0] h; always @(posedge clk) h <= d; bind bindm mon m0(.clk(clk), .x(h), .y()); assign o = m0.y; endmodule
//// evt
module evt(input clk, input [3:0] d, output reg [3:0] q); event e; always @(posedge clk) if (d[0]) ->e; always @(e) q <= d; endmodule
//// inits
module inits(input clk, input [3:0] d, output reg [3:0] q, r, output [3:0] s); reg [3:0] a = 3, b; initial begin b = a + 1; q = b; end initial r <= a; assign s = b; always @(posedge clk) begin q <= q + d; r <= r ^ q; end endmodule
//// initcomb
module initcomb(input clk, input [3:0] d, output reg [3:0] q); wire [3:0] w = 4'd7; initial q = w; always @(posedge clk) q <= q + d; endmodule
//// nested
module nested(input clk, input [7:0] d, output reg [7:0] q); function automatic [7:0] fact(input [7:0] n); if (n < 2) fact = 1; else fact = n * fact(n-1); endfunction localparam F = fact(5); always @(posedge clk) q <= d + F[7:0] + fact(d[1:0]); endmodule
//// disableb
module disableb(input clk, input [7:0] d, output reg [3:0] q); integer i; always @(posedge clk) begin : blk q <= 8; for (i=0;i<8;i=i+1) begin : l if (d[i]) begin q <= i; disable blk; end if (i==3 && d[7]) disable l; end end endmodule
//// brk
module brk(input clk, input [7:0] d, output reg [3:0] q, n); always_ff @(posedge clk) begin n <= 0; for (int i=0;i<8;i++) begin if (i==2 && d[7]) continue; if (d[i]) begin q <= i; break; end n <= i; end end endmodule
//// retn
module retn(input [7:0] d, output [3:0] q); function automatic logic [3:0] f(logic [7:0] x); foreach (x[i]) if (x[i]) return i; return 15; endfunction assign q = f(d); endmodule
