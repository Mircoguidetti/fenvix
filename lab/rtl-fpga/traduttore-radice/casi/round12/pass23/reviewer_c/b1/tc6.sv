
module tc6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; assign y=(s inside {[-8'sd4:8'sd4],8'sd100})&&en; assign e=en&&(a[7:0]==100||a[7:0]<=4||a[7:0]>=8'hfc); endmodule 
