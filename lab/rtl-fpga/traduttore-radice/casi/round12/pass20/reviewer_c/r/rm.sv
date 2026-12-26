interface b #(parameter logic [7:0] P = 0); wire [7:0] v = P; endinterface
module t_rm(input clk, input a, output [7:0] o); b #(.P({<<{4'b0001}})) x(); assign o = x.v; endmodule
