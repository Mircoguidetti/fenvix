//C clk=2
module sub #(parameter P = 3)(input [7:0] a, output [15:0] y); assign y = (a + P) >>> 1 ; wire [15:0] z = {a, 8'h80}; endmodule
module c1(input clk, input [7:0] a, output [15:0] y, z, w, v);
 sub #(8'd200) s0(a, y); sub #(8'shC8) s1(a, z); sub #(4'd3) s2(a, w); sub #(3) s3(a, v);
endmodule
