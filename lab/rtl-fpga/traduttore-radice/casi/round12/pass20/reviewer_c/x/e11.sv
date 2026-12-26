module c #(parameter V = 6)(input signed [7:0] a, output o); assign o = a > V; endmodule
module t_e11 #(parameter [7:0] TH = 5)(input clk, input [7:0] a, output o); c #(.V(TH)) u(a, o); endmodule
