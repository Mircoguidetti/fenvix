//C clk=2
module k #(int W=1)(input [W-1:0] x, output [W-1:0] y); assign y = x; endmodule
module t(input clk, input [2:0] iu, input signed [2:0] is, output logic signed [15:0] o0, output logic [3:0] o1, output logic signed [16:0] o2, output logic signed [63:0] o3, output logic signed [62:0] o4, output logic signed [64:0] o5, output logic signed [15:0] o6, output logic [63:0] o7);

always_comb begin logic signed [15:0] a; logic signed [15:0] b; o0 = 0; for (int k = -2; k < 3; k++) begin a = 16'sh8d40; b = 16'(k); o0 = o0 ^ ((-(a > b)) - is); end end
always_comb begin logic [3:0] a; logic [95:0] b; a = 4'h1; b = 96'h7fffffffffffffffffffffff; o1 = ((a ~^ b)) ^ iu; end
always_comb begin logic signed [16:0] a; logic signed [16:0] b; a = 17'shffff; b = 17'shffff; if (iu[0]) a = 17'sh1fffe; o2 = ((a + b)) - is; end
wire signed [62:0] p3a; wire signed [62:0] p3b; k #(63) u3a(63'sh7ffffffffffffffe,p3a); k #(63) u3b(63'sh21f72dba35fbbc71,p3b); assign o3 = (~(p3a & p3b)) ^ is;
always_comb begin logic signed [62:0] a; logic signed [62:0] b; o4 = 0; for (int k = -2; k < 3; k++) begin a = 63'sh2; b = 63'(k); o4 = o4 ^ ((~(a < b)) - is); end end
always_comb begin logic signed [64:0] a; logic [47:0] b; o5 = 0; for (int k = -2; k < 3; k++) begin a = 65'sh0; b = 48'(k); o5 = o5 ^ ((~(a >>> b)) ^ iu); end end
always_comb begin logic signed [15:0] a; logic signed [15:0] b; o6 = 0; for (int k = -2; k < 3; k++) begin a = 16'sh8000; b = 16'(k); o6 = o6 ^ ((-(a % b)) - is); end end
always_comb begin logic [31:0] a; logic signed [31:0] b; a = 32'h1; b = 32'shb9abef9f; o7 = (~(a | b)) + iu; end
endmodule
