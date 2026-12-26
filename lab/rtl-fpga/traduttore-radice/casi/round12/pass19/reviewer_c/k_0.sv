// ==ch
module t(input clk, input [7:0] d, output reg [7:0] q);
`define CHK(c) assert (c);
reg [7:0] n;
always @(posedge clk) begin n <= n + 1; if (d[0]) `CHK(d != 8'hff) else q <= d; end
endmodule
// ==spec_mac
`define SP specify (a => q) = 3; endspecify
module t(input a, output q);
assign q = ~a;
`SP
endmodule
// ==inc
module t(input clk, input signed [7:0] a, input [7:0] b, output reg [15:0] q);
always @(posedge clk) begin case (b) a**2: q <= 1; default: q <= b + a**3; endcase end
endmodule
// ==idxpow
module t(input signed [3:0] a, input [15:0] b, output q, output [3:0] z);
assign q = b[a**2]; assign z = b[(a**2) & 8'h0c +: 4];
endmodule
// ==pinpow
module s(input [15:0] x, output [15:0] y); assign y = x; endmodule
module t(input signed [3:0] a, input [7:0] b, output [15:0] q);
s u(b + a**3, q);
endmodule
// ==divneg
module t(input signed [3:0] a, input [7:0] b, output [15:0] q, r);
assign q = b + a / 4'sd3; assign r = b + (a >>> 1) + -a;
endmodule
// ==condsig
module t(input signed [3:0] a, input [7:0] b, input c, output [15:0] q, r);
assign q = c ? a : b; assign r = {8'd0, b} * (c ? a : 4'sd2);
endmodule
// ==funsig
module t(input signed [3:0] a, input [7:0] b, output [15:0] q);
function signed [3:0] f(input signed [3:0] x); f = x - 1; endfunction
assign q = b + f(a);
endmodule
// ==modneg
module t(input signed [7:0] a, input signed [3:0] m, input [7:0] b, output [15:0] q, output [15:0] r);
assign q = b + (a % m); assign r = b + (a / m);
endmodule
// ==shr
module t(input signed [7:0] a, input [2:0] m, input [7:0] b, output [15:0] q, output r);
assign q = b | (a >>> m); assign r = (a >>> m) < b;
endmodule
// ==streampin
module s(input [7:0] x, output [7:0] y); assign y = x; endmodule
module t(input clk, input [2:0] a, output [7:0] q, output [7:0] r, output reg [7:0] w);
assign q = {<<{a}}; assign r = 8'({<<{a}}) | 8'd0; always @(posedge clk) w <= 8'({<<{a}});
endmodule
