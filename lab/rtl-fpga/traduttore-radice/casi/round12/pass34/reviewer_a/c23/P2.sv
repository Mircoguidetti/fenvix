module t(input clk, input e, input [7:0] d, output [31:0] o);
 reg [3:0] m; always @(posedge clk) m[3 +: 2] <= {e, d[0]}; assign o = m;
endmodule
