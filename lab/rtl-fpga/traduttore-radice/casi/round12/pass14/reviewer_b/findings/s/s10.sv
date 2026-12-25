module t_s10(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
always @(posedge clk) if (d == 8'bx) q <= 1; else if (d === 8'h1x) q <= 2; else q <= d[0] ? 8'bx : d; endmodule
