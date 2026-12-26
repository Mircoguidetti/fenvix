//C clk=2
module sub #(parameter logic [3:0] P = 1)(input [7:0] a, output [7:0] y); assign y = 8'(P + 4'd9) ^ a; wire [7:0] z = (a[3:0] + P) inside {4'd0, 20}; endmodule
module v1(input clk, input [7:0] a, output [7:0] y, z); sub #(9) s0(a, y); sub #(10) s1(a, z); endmodule
