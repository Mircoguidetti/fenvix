module t_s19(input clk, input [2:0] i, input [7:0] d, output [7:0] q, output [23:0] o); //CLK clk=2
reg [7:0] m[0:2]; always @(posedge clk) if (i < 6) m[i - 1] <= d; assign q = m[i[1:0]]; assign o = {m[0], m[1], m[2]}; endmodule
