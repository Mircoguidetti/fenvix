//C clk=2
module k #(int W=1)(input [W-1:0] x, output [W-1:0] y); assign y = x; endmodule
module t(input clk, input [2:0] iu, input signed [2:0] is, output logic signed [95:0] o0, output logic [63:0] o1, output logic signed [95:0] o2, output logic signed [95:0] o3, output logic signed [63:0] o4, output logic signed [7:0] o5, output logic [63:0] o6, output logic signed [0:0] o7);



always_comb begin logic signed [32:0] a; logic [32:0] b; a = 33'sh1; b = 33'h1fffffffe; o0 = (-(a <= b)) + iu; end
always_comb begin logic [30:0] a; logic [30:0] b; o1 = 0; for (int k = -2; k < 3; k++) begin a = 31'h0; b = 31'(k); o1 = o1 ^ (((a ^ b)) - iu); end end
wire signed [62:0] p2a; wire signed [64:0] p2b; k #(63) u2a(63'sh2,p2a); k #(65) u2b(65'sh2,p2b); assign o2 = ((p2a ^ p2b)) - is;
always_comb begin logic signed [3:0] a, c; logic [32:0] b; c = 4'sh8; b = 33'hffffffff; a = c ^ (c ^ 4'sh8); o3 = (~(a % b)) - iu; end
always_comb begin logic signed [95:0] a; logic [95:0] b; a = 96'shfdb332b2d98e88d7e6c9f49a; b = 96'h0; o4 = ((a ^ b)) ^ iu; end
wire signed [7:0] p5a; wire signed [7:0] p5b; k #(8) u5a(8'sh7f,p5a); k #(8) u5b(8'sh58,p5b); assign o5 = (~(p5a == p5b)) + is;
wire [32:0] p6a; wire [47:0] p6b; k #(33) u6a(33'h3,p6a); k #(48) u6b(48'hffffffffffff,p6b); assign o6 = ((p6a << p6b)) ^ iu;
always_comb begin logic signed [0:0] a; logic signed [32:0] b; a = 1'sh0; b = 33'sh1ffffffff; if (iu[0]) a = 1'sh1; o7 = ((a % b)) ^ is; end
endmodule
