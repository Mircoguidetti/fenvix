module t(input clk, input e, input [7:0] d, input [1:0] n, output [31:0] o);
 reg [3:0] m [0:3]; always @(posedge clk) m[d[6:5]][n*2 +: 2] <= {e, d[0]}; assign o = m[d[6:5]];
endmodule
