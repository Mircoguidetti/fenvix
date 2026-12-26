//C clk=2
module sub #(parameter P = 3)(output [15:0] y, output [7:0] b); assign y = P; assign b = $bits(P); endmodule
module c2(input clk, output [15:0] y, z, w, v, output [7:0] a, b, c, d);
 sub #(8'd200) s0(y, a); sub #(8'shC8) s1(z, b); sub #(16'hffff) s2(w, c); sub #(16'shffff) s3(v, d);
endmodule
