module t_s3(input clk, input [7:0] d, input [3:0] i, output reg [7:0] q, output [7:0] r); //CLK clk=2
reg [7:0] m [0:9]; always @(posedge clk) begin m[i] <= d; q <= m[i]; end assign r = m[d[3:0]]; endmodule
