module sx1(input [7:0] x, output signed [3:0] o, output [7:0] p); assign o = x[3:0]; assign p = x; endmodule
module nn(input a, input [1:0] b, output o, output [1:0] q); assign o = ~a; assign q = b + a; endmodule
module ap(input logic [3:0] m [3:0], output logic [3:0] n [0:3]); assign n = m; endmodule
module t_oa(input [3:0] a, output [7:0] y, z); localparam signed [3:0] P = 4'd9; localparam Q = 4'sd9; localparam byte R = 8'hf0; assign y = P; assign z = Q + R + a; endmodule //S a=0 //O y,z //W f9 : Q+R+a unsigned 8 bits: 09+f0=f9
