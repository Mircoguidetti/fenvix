//C clk=2
module k #(int W=1)(input [W-1:0] x, output [W-1:0] y); assign y = x; endmodule
module t(input clk, input [2:0] iu, input signed [2:0] is, output logic signed [3:0] o0, output logic signed [95:0] o1, output logic signed [17:0] o2, output logic signed [63:0] o3, output logic signed [95:0] o4, output logic signed [95:0] o5, output logic [95:0] o6, output logic signed [33:0] o7);



always_comb begin logic signed [3:0] a; logic [16:0] b; a = 4'sh0; b = 17'h1ffff; o0 = ((a >>> b)) ^ iu; end
always_comb begin logic signed [30:0] a; logic [30:0] b; a = 31'sh2; b = 31'h7ffffffe; o1 = (-(a << b)) ^ iu; end
always_comb begin logic signed [16:0] a; logic signed [16:0] b; o2 = 0; for (int k = -2; k < 3; k++) begin a = 17'sh1ffff; b = 17'(k); o2 = o2 ^ (((a < b)) + is); end end
always_comb begin logic signed [63:0] a, c; logic signed [63:0] b; c = 64'sh441b2343aab132a9; b = 64'sh8000000000000000; a = c ^ (c ^ 64'shb97f13b221d44839); o3 = (-(a | b)) ^ is; end
wire signed [63:0] p4a; wire [63:0] p4b; k #(64) u4a(64'sh7fffffffffffffff,p4a); k #(64) u4b(64'h0,p4b); assign o4 = (~(p4a == p4b)) - iu;
always_comb begin logic signed [95:0] a, c; logic [30:0] b; c = 96'shffffffffffffffffffffffff; b = 31'h7ffffffe; a = c ^ (c ^ 96'sh1110cfe1a2c3792df5811e2e); o5 = (-(a > b)) + iu; end
wire [63:0] p6a; wire signed [7:0] p6b; k #(64) u6a(64'hffffffffffffffff,p6a); k #(8) u6b(8'sh7f,p6b); assign o6 = (p6a ** p6b) ^ iu;
wire signed [32:0] p7a; wire signed [32:0] p7b; k #(33) u7a(33'sh2,p7a); k #(33) u7b(33'shbcba13ad,p7b); assign o7 = (~(p7a % p7b)) ^ is;
endmodule
