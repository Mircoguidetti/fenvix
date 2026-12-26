module c #(parameter V = 5)(input signed [7:0] a, output o); assign o = a > V; endmodule
module t_e9(input clk, input [7:0] a, output o); c #(.V(8'd5)) u(a, o); endmodule
