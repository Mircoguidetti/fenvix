module sx1(input [7:0] x, output signed [3:0] o, output [7:0] p); assign o = x[3:0]; assign p = x; endmodule
module nn(input a, input [1:0] b, output o, output [1:0] q); assign o = ~a; assign q = b + a; endmodule
module ap(input logic [3:0] m [3:0], output logic [3:0] n [0:3]); assign n = m; endmodule
module t_o2(input [3:0] a, input [7:0] b, output [3:0] y, output [7:0] z); nn u [0:3] (.a(a), .b(b), .o(y), .q(z)); endmodule //S a=1,b=27 //O y,z //W e 18 (b=00 01 10 11; +a lsb -> 00): 00011000=18
