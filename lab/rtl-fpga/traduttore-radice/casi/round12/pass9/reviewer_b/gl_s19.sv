//C clk=2
module k #(int W=1)(input [W-1:0] x, output [W-1:0] y); assign y = x; endmodule
module t(input clk, input [2:0] iu, input signed [2:0] is, output logic [63:0] o0, output logic signed [95:0] o1, output logic [95:0] o2, output logic signed [63:0] o3, output logic signed [96:0] o4, output logic signed [95:0] o5, output logic [95:0] o6, output logic signed [32:0] o7);

function automatic logic [95:0] f6(logic [32:0] a, logic [30:0] b); return a | b; endfunction

wire [47:0] p0a; wire signed [47:0] p0b; k #(48) u0a(48'h161478c89aa4,p0a); k #(48) u0b(48'sh7fffffffffff,p0b); assign o0 = ((p0a << p0b)) ^ iu;
always_comb begin logic signed [47:0] a; logic [47:0] b; o1 = 0; for (int k = -2; k < 3; k++) begin a = 48'shfc25718c28f; b = 48'(k); o1 = o1 ^ (((a <<< b)) + iu); end end
always_comb begin logic [95:0] a; logic [95:0] b; b = 96'h1; case (iu[1:0]) 0: a = 96'h1; 1: a = 96'h3; default: a = 96'h7fffffffffffffffffffffff; endcase o2 = (-(a - b)) + iu; end
always_comb begin logic signed [31:0] a; logic signed [95:0] b; o3 = 0; for (int k = -2; k < 3; k++) begin a = 32'sh353a41cd; b = 96'(k); o3 = o3 ^ (((a >> b)) + is); end end
always_comb begin logic signed [95:0] a; logic signed [95:0] b; a = 96'sh543afebce3c6992a88ac6e5d; b = 96'sh67df3be9f1831365d5d69f01; o4 = (-(a == b)) ^ is; end
always_comb begin logic signed [0:0] a; logic [0:0] b; o5 = 0; for (int k = -2; k < 3; k++) begin a = 1'sh0; b = 1'(k); o5 = o5 ^ (((a | b)) + iu); end end
assign o6 = f6(33'h100000000, 31'h44be7a6c) + iu;
wire signed [31:0] p7a; wire [31:0] p7b; k #(32) u7a(32'sh7fffffff,p7a); k #(32) u7b(32'h80000000,p7b); assign o7 = (~(p7a - p7b)) ^ iu;
endmodule
