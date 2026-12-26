
module tn31(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; assign y=s<$signed(b[7:0])&&s inside {[-8'sd4:8'sd4]}; assign e=($signed(a[7:0])<$signed(b[7:0]))&&(a[7:0]<=4||a[7:0]>=8'hfc); endmodule 
