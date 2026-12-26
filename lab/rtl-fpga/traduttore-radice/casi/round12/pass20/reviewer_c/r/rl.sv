interface b #(parameter logic [0:3] P = 0); wire [0:3] v = P; endinterface
module t_rl(input clk, input a, output [3:0] o); b #(.P('{1,0,0,0})) x(); assign o = x.v; endmodule
