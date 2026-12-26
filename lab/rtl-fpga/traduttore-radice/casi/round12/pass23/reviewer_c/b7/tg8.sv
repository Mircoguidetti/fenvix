
module tg8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; logic [2:0] h; assign h=s inside {[-3:3]}?1:s inside {[-9:9]}?2:4; assign y=h; assign e=(a[7:0]<=3||a[7:0]>=253)?1:(a[7:0]<=9||a[7:0]>=247)?2:4; endmodule 
