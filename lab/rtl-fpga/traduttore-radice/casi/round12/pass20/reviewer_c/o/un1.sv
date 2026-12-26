interface i #(parameter P = 1); wire [15:0] v = P; endinterface
module t_un1(input clk, input a, output [15:0] o); i #(8'd200 + 8'd100) x(); assign o = x.v; endmodule
