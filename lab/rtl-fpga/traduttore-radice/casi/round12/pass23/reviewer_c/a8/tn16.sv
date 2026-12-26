
module tn16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] z; assign z=a[7:0]+b[7:0]; assign y={a[7:0]+b[7:0]}; assign e=z; endmodule 
