module t(input clk, output [39:0] y,e,y1,e1,y2,e2); localparam O='1; assign y=O; assign e=1; parameter Z='1; assign y1={8'd0,Z}; assign e1=1; assign y2=$bits(O); assign e2=1; endmodule
