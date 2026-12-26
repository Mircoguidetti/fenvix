
module to8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [3:0] s; assign s=a; int z; assign z=2**s; assign y=z; assign e=a[3]?0:32'd1<<a[2:0]; endmodule 
