module s(inout [3:0] p, input [3:0] a, input e); assign p = e ? a : 4'bzzzz; endmodule
module t(input clk, input [3:0] a, b, input e, output reg [3:0] q); wire [3:0] bus; s u(bus, a, e); s v(bus, b, ~e); always @(posedge clk) q <= bus; endmodule
