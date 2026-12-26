
module to9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [3:0] s; assign s=a; int z; assign z=(-1)**s; assign y=z; assign e=a[0]?32'hffffffff:1; endmodule 
