module s(input clk, input logic [3:0] e = 4'd9, output [3:0] q); assign q = e; endmodule
module t(input clk, input [3:0] d, output [3:0] y); logic [7:0] w; always_ff @(posedge clk) w <= {w[3:0],d}; s u(clk, w[7:4], y); endmodule
