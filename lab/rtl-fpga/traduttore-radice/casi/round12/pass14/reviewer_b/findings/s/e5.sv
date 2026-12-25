module t_e5(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
reg c2; initial c2 = 0; always #5 c2 = ~c2; always @(posedge c2) q <= d; endmodule
