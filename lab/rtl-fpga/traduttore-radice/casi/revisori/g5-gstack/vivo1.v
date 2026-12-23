module t(input clk, input [7:0] x, output [7:0] y, output reg [7:0] z);
reg [7:0] a; always @(posedge clk) begin a <= x; z <= a; end
assign y = a ^ x;
endmodule
