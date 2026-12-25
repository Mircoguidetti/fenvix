module wo(input [3:0] a, output [3:0] y); assign y = a ^ 4'h5; endmodule
module nn_wor_ports(input clk, input [3:0] a, b, output [3:0] q); wor [3:0] w; wo u(a, w); wo v(b, w); assign q = w; endmodule
