// ==cx1
module t(input [3:0] a, output reg [1:0] q);
always_comb case (a) 4'b1x0x: q = 1; 4'b1000: q = 2; default: q = 0; endcase
endmodule
// ==cx2
module t(input [3:0] a, output reg [1:0] q);
always_comb casez (a) 4'b1x0?: q = 1; 4'b100?: q = 2; default: q = 0; endcase
endmodule
// ==cx3
module t(input [3:0] a, output q, r, s);
assign q = a === 4'b1x00; assign r = a !== 4'bxxxx; assign s = a[0] === 1'bx;
endmodule
// ==cx4
module t(input [3:0] a, output reg [1:0] q);
localparam [3:0] K = 4'b1xxx;
always_comb case (a) K: q = 1; 4'b1000: q = 2; default: q = 0; endcase
endmodule
// ==cx5
module t(input [3:0] a, output reg [1:0] q);
always_comb case (a) 4'bz: q = 1; 4'b1000: q = 2; default: q = 0; endcase
endmodule
// ==cx6
module t(input [3:0] a, output q, r);
localparam [3:0] K = 4'b1xx0;
assign q = a ==? K; assign r = a === K;
endmodule
// ==cx7
module t(input [3:0] a, output q, r);
assign q = (a[0] ? 1'bx : 1'b1) === 1'b1; assign r = $isunknown(a);
endmodule
// ==cx8
module t(input clk, input [3:0] a, output reg q);
always @(posedge clk) if (a > 4'bxx00) q <= 1; else q <= 0;
endmodule
// ==cx9
module t(input [3:0] a, output reg q);
always_comb if (a[1:0] == 2'b0x) q = 1; else q = 0;
endmodule
// ==cx10
module t(input [3:0] a, output reg [1:0] q);
always_comb casex (a) 4'b1x0z: q = 1; 4'b1xx1: q = 2; default: q = 0; endcase
endmodule
// ==cx11
module t(input [3:0] a, output reg [1:0] q);
always_comb case (1'b1) a[0]: q = 1; a[1] === 1'bx: q = 2; default: q = 0; endcase
endmodule
// ==cx12
module t(input [3:0] a, output [3:0] q);
function [3:0] f(input [3:0] x, input [3:0] y); f = (x == y) ? 4'd3 : 4'd1; endfunction
assign q = f(a, 4'b0x00);
endmodule
// ==cx13
module s #(parameter [3:0] K = 0) (input [3:0] a, output q); assign q = a == K; endmodule
module t(input [3:0] a, output q);
s #(.K(4'b01xx)) u(a, q);
endmodule
// ==cx14
module s(input [3:0] a, k, output q); assign q = a == k; endmodule
module t(input [3:0] a, output q);
s u(a, 4'b01xx, q);
endmodule
// ==ord_case
module t(input [3:0] a, output reg [1:0] q);
wire [3:0] k = 4'b01zz;
always_comb if (a == k) q = 1; else q = 0;
endmodule
