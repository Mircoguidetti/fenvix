//C clk=2
module k #(int W=1)(input [W-1:0] x, output [W-1:0] y); assign y = x; endmodule
module t(input clk, input [2:0] iu, input signed [2:0] is, output logic signed [62:0] o0, output logic signed [95:0] o1, output logic [32:0] o2, output logic signed [64:0] o3, output logic [95:0] o4, output logic signed [95:0] o5, output logic signed [63:0] o6, output logic [95:0] o7);
function automatic logic signed [64:0] f3(logic signed [63:0] a, logic signed [63:0] b); return a ** b; endfunction
function automatic logic [95:0] f7(logic [3:0] a, logic signed [3:0] b); return a == b; endfunction
always_comb begin logic signed [62:0] a; logic signed [30:0] b; b = 31'sh7ffffffe; case (iu[1:0]) 0: a = 63'sh2; 1: a = 63'sh3; default: a = 63'sh3; endcase o0 = (-(a <<< b)) ^ is; end
always_comb begin logic signed [31:0] a; logic [31:0] b; a = 32'sh1; b = 32'h3; o1 = ((a >>> b)) ^ iu; end
always_comb begin logic [32:0] a; logic [32:0] b; o2 = 0; for (int k = -2; k < 3; k++) begin a = 33'h1; b = 33'(k); o2 = o2 ^ (((a * b)) + iu); end end
assign o3 = f3(64'sh7fffffffffffffff, 64'sha2d45ffae45e5fd8) - is;
always_comb begin logic [3:0] a; logic [30:0] b; a = 4'h3; b = 31'h0; if (iu[0]) a = 4'hb; o4 = (~(a <= b)) - iu; end
always_comb begin logic signed [30:0] a, c; logic signed [95:0] b; c = 31'sh2; b = 96'shffffffffffffffffffffffff; a = c ^ (c ^ 31'sh40000000); o5 = (-(a % b)) ^ is; end
always_comb begin logic signed [32:0] a; logic signed [32:0] b; o6 = 0; for (int k = -2; k < 3; k++) begin a = 33'sh100000000; b = 33'(k); o6 = o6 ^ ((~(a >> b)) ^ is); end end
assign o7 = f7(4'h2, 4'sh8) + iu;
endmodule
