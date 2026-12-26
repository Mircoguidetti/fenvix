//C clk=2
module sub #(parameter P = 3)(output [39:0] y, output o); assign y = P; assign o = P < 0; endmodule
module c3(input clk, output [39:0] y, z, w, v, output a, b, c, d);
 sub #(64'hffffffffffffffff) s0(y, a); sub #(64'shffffffffffffffff) s1(z, b); sub #(33'h1ffffffff) s2(w, c); sub #(33'sh1ffffffff) s3(v, d);
endmodule
