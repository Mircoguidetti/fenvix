//C clk=2
module v_latinit(input clk, input en, input [3:0] d, output reg [3:0] y, output reg [3:0] q); initial y = 4'd9; always @* if (en) y = d; always @(posedge clk) q <= y; endmodule
