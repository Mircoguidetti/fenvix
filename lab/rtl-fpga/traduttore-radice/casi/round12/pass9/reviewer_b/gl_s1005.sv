//C clk=2
module k #(int W=1)(input [W-1:0] x, output [W-1:0] y); assign y = x; endmodule
module t(input clk, input [2:0] iu, input signed [2:0] is, output logic signed [31:0] o0, output logic signed [16:0] o1, output logic signed [95:0] o2, output logic [8:0] o3, output logic signed [95:0] o4, output logic signed [95:0] o5, output logic [48:0] o6, output logic signed [30:0] o7);
function automatic logic signed [16:0] f1(logic signed [16:0] a, logic [3:0] b); return a & b; endfunction


always_comb begin logic signed [30:0] a, c; logic signed [64:0] b; c = 31'sh0; b = 65'sh2; a = c ^ (c ^ 31'sh7fffffff); o0 = ((a >> b)) ^ is; end
assign o1 = f1(17'sh0, 4'h1) ^ iu;
always_comb begin logic signed [3:0] a; logic [32:0] b; a = 4'sh8; b = 33'h1fffffffe; o2 = ((a << b)) ^ iu; end
always_comb begin logic [7:0] a; logic [0:0] b; a = 8'he0; b = 1'h0; o3 = (-(a >= b)) ^ iu; end
always_comb begin logic signed [3:0] a; logic signed [62:0] b; a = 4'sh0; b = 63'sh7ffffffffffffffe; if (iu[0]) a = 4'sh0; o4 = (a ** b) - is; end
wire signed [95:0] p5a; wire signed [95:0] p5b; k #(96) u5a(96'sh9de061e6fcb26b75c5f08093,p5a); k #(96) u5b(96'sh1,p5b); assign o5 = ((p5a & p5b)) - is;
always_comb begin logic [47:0] a, c; logic [3:0] b; c = 48'h3; b = 4'h8; a = c ^ (c ^ 48'h1); o6 = ((a >= b)) - iu; end
wire signed [30:0] p7a; wire signed [30:0] p7b; k #(31) u7a(31'sh3eaf0837,p7a); k #(31) u7b(31'sh3,p7b); assign o7 = ((p7a - p7b)) + is;
endmodule
