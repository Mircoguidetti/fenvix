//C clk=2
module k #(int W=1)(input [W-1:0] x, output [W-1:0] y); assign y = x; endmodule
module t(input clk, input [2:0] iu, input signed [2:0] is, output logic signed [95:0] o0, output logic [16:0] o1, output logic [62:0] o2, output logic [4:0] o3, output logic [95:0] o4, output logic [32:0] o5, output logic signed [95:0] o6, output logic [64:0] o7);
function automatic logic [95:0] f4(logic [16:0] a, logic [16:0] b); return a <<< b; endfunction
always_comb begin logic signed [62:0] a; logic signed [0:0] b; o0 = 0; for (int k = -2; k < 3; k++) begin a = 63'sh7f575402ffd08555; b = 1'(k); o0 = o0 ^ ((a ** b) - is); end end
always_comb begin logic [15:0] a; logic [16:0] b; o1 = 0; for (int k = -2; k < 3; k++) begin a = 16'h2; b = 17'(k); o1 = o1 ^ (((a == b)) ^ iu); end end
always_comb begin logic [62:0] a; logic signed [0:0] b; o2 = 0; for (int k = -2; k < 3; k++) begin a = 63'h7ffffffffffffffe; b = 1'(k); o2 = o2 ^ (((a ~^ b)) ^ iu); end end
always_comb begin logic [3:0] a; logic [3:0] b; b = 4'ha; case (iu[1:0]) 0: a = 4'h2; 1: a = 4'h2; default: a = 4'h0; endcase o3 = ((a > b)) + iu; end
assign o4 = f4(17'h18155, 17'h0) + iu;
always_comb begin logic [31:0] a, c; logic signed [31:0] b; c = 32'h80000000; b = 32'sh2; a = c ^ (c ^ 32'h0); o5 = ((a > b)) - iu; end
always_comb begin logic signed [95:0] a; logic signed [95:0] b; b = 96'sh0; case (iu[1:0]) 0: a = 96'shfffffffffffffffffffffffe; 1: a = 96'sh2ad4e7de45711cd8943254d0; default: a = 96'shbfc7c1a95dd7ca5612b6e3e8; endcase o6 = ((a <= b)) ^ is; end
always_comb begin logic [63:0] a; logic [63:0] b; a = 64'h0; b = 64'h8a99608cefcd7b69; if (iu[0]) a = 64'h2; o7 = ((a > b)) - iu; end
endmodule
