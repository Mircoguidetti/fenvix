//C clk=2
module sub #(parameter logic [3:0] P = 1)(input [3:0] a, output [7:0] y); assign y = (a + P) inside {4'd0, 20}; endmodule
module v2(input clk, input [3:0] a, output [7:0] y, z); sub #(9) s0(a, y); sub #(10) s1(a, z); endmodule
