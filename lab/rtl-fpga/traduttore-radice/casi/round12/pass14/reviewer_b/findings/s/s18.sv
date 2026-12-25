module t_s18(input clk, input [70:0] d, input [6:0] i, output reg [7:0] q, output reg [70:0] w); //CLK clk=2
always @(posedge clk) begin q <= d[i +: 8]; w <= d >> i; w[i[5:0]] <= d[3]; end endmodule
