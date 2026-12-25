module sx1(input [7:0] x, output signed [3:0] o, output [7:0] p); assign o = x[3:0]; assign p = x; endmodule
module nn(input a, input [1:0] b, output o, output [1:0] q); assign o = ~a; assign q = b + a; endmodule
module ap(input logic [3:0] m [3:0], output logic [3:0] n [0:3]); assign n = m; endmodule
module t_o7(input signed [3:0] a, input [1:0] s, output logic [7:0] y); always_comb case (s) 0: y = a[3:0]; 1: y = {a}; 2: y = a; default: y = s[0] ? a : 4'sd1; endcase endmodule //S a=9,s=0;s=1;s=2;s=3 //O y //W 9 9 f9 f9
