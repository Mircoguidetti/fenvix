//C clk=2
module s(input w, output reg [3:0] y); always @(w) y = 5; endmodule
module t(input clk, a, input [3:0] d, output [3:0] y, z); s u(1'b0, y); s v(a, z); endmodule
