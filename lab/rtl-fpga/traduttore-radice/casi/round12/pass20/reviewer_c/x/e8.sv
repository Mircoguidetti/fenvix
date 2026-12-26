module c #(parameter V = -1)(input signed [7:0] a, output o); assign o = a > V; endmodule
module t_e8(input clk, input [7:0] a, output o); c #(.V(32'hffffffff)) u(a, o); endmodule
