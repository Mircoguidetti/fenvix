//# param
module c #(parameter [31:0] P = 0)(input [7:0] d, output [31:0] o); assign o = P + d; endmodule
module t(input clk, input [7:0] d, output [31:0] o); localparam signed [7:0] S = -9; c #(.P(32'd100 + 32'(S >>> 1))) u(d, o); endmodule
