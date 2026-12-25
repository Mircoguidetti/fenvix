module t_s9(input clk, input [2:0] i, input [7:0] d, output reg [7:0] q, output [7:0] p); //CLK clk=2
reg [7:0] m [1:4]; always @(posedge clk) begin m[i] <= d; q <= m[3'(i + 1)]; end assign p = m[i]; endmodule
