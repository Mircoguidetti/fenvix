// c3 child register with a value
module s(input clk, output logic [7:0] q = 8'd5); always @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [7:0] y, output reg [7:0] r); logic [7:0] m [0:1] = '{8'd1, 8'd2}; s u(clk, m[0]); initial r = m[0]; assign y = m[1]; endmodule
