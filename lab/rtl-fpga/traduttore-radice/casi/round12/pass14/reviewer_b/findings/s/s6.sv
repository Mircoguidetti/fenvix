module t_s6(input clk, input [7:0] a, b, output reg [7:0] q, r); //CLK clk=2
always @(posedge clk) begin q <= a / b; r <= a % b; end endmodule
