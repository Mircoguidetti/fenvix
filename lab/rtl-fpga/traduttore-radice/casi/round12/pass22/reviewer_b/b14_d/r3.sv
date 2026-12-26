module t(input clk, output [127:0] y,e,y1,e1,y2,e2,y3,e3); parameter A=5; localparam C={1,2}; assign y=C; assign e={32'd1,32'd2}; endmodule
