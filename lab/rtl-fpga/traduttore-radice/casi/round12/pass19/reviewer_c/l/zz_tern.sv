module t(input clk, input [7:0] d, output [7:0] q);
wire [2:0] z; assign z = 0;
assign q = (z / z) ? d : ~d;
endmodule
