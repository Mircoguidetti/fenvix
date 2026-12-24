//C clk=2
module v_combinit(input clk, input [3:0] d, output reg [3:0] y, output reg [3:0] q); initial y = 4'd9; always @(d) y = d + 1; always @(posedge clk) q <= y; endmodule
