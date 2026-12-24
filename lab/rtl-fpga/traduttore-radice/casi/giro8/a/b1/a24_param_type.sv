module c #(parameter type T = logic [3:0], parameter T P = 5)(input clk, input T d, output T q); always @(posedge clk) q <= d + P; endmodule
module a24_param_type(input clk, input [7:0] d, output [7:0] q, output [3:0] r);
c #(.T(logic signed [7:0]), .P(-3)) u(clk, d, q); c v(clk, d[3:0], r);
endmodule
