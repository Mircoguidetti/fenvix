module t(input clk, input e, input [7:0] d, output o);
 reg [3:0] m [0:3]; always @(posedge clk) m[d[6:5]][3 +: 2] <= {e, d[0]}; assign o = m[d[6:5]] == 4'd8;
endmodule
