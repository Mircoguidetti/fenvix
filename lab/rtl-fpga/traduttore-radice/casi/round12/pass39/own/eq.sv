module q1(input [15:0] cnt, d, output [3:0] y); logic [16:1] v; assign v=d; assign y = cnt == 16'd15 ? v[cnt +: 4] : 4'd0; endmodule
module q2(input [15:0] cnt, d, output [3:0] y); logic [16:1] v; assign v=d; assign y = cnt == 16'd0 ? v[cnt +: 4] : 4'd0; endmodule
module q3(input signed [15:0] cnt, input [15:0] d, output [3:0] y); logic [16:1] v; assign v=d; assign y = cnt == -1 ? v[cnt +: 4] : 4'd0; endmodule
module q4(input [15:0] cnt, input e, input [15:0] d, output [3:0] y); logic [16:1] v; assign v=d; assign y = (cnt == 0 && e) ? v[cnt +: 4] : 4'd0; endmodule
