//C clk=2,ck=4@1 rn rs
module case_414880106 (clk, ck, rn, rs, a, b, c, o, p, q);
input clk, ck, rn, rs; input [7:0] a; input [15:0] b; input [3:0] c; output [31:0] o; output [15:0] p; output q;
function [10:0] fn0; input signed [6:0] x; input [3:0] y; integer i; integer n; reg [6:0] t; begin for (i = 0; i < 11; i = i + 1) fn0[i] = x[i % 7] ^ y[1]; end endfunction
function [10:0] fn1; input [10:0] x; input [3:0] y; integer i; integer n; reg [10:0] t; begin t = x; for (i = 0; i < 11; i = i + 1) if (y[i % 4]) t = {t[9:0], t[10] ^ t[0]}; fn1 = t; end endfunction
task tk0; input [7:0] x; input m; output [7:0] o; inout [7:0] p; integer k; begin o = x; if (m) begin o = o + 1; p = {x, m}; end else p = ~x; for (k = 0; k < 8; k = k + 2) o[k] = o[k] ^ m; end endtask
reg [7:0] r0; reg [15:0] r1; wire [7:0] w0 = a ^ 8'h0f; integer k; reg [15:0] y; reg [7:0] s, v; reg [31:0] z; reg [7:0] m [0:15];
always @(negedge ck or negedge rn) if (!rn) r0 <= 0; else r0 <= fn0((r0 + (b - a)), fn1(b, (r1 > r1 ? b : a)));
always @(posedge clk) r1 <= (b - {r0, r1});
always @* begin y = b[15:8]; if (r0[1]) y = fn0(((c == c ? w0 : r1) == r1 ? r0 : (r0 - r0)), (a ^ a)); else y[7] = a; end
always @(posedge clk) begin : pt reg [7:0] g; g = r0; tk0(r1[15:9], c[1], s, g);  v = g; if (c[2]) begin tk0(v, c[3], v[7:0], s); end end
always @(negedge ck) begin if (c[3]) m[w0[7:4]] <= {r1, a}; for (k = 0; k < 4; k = k + 1) z[8*k +: 8] <= m[k + c[0]] ^ r1; end
or (q, a[0], r1[3], ^y); assign o = z ^ {s, v, r0, 8'd0} ^ fn0(b, c); assign p = y ^ r1;
endmodule
