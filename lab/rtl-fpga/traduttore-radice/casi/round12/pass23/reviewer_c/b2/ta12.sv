
module ta12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; wire g=s inside {[-10:10]}; assign y=g; assign e=s>=-10&&s<=10; endmodule 
