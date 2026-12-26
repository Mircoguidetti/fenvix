
module tn7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [1:0][15:0] s; assign s='{default:a[7:0]+b[7:0]}; assign y=s; assign e={2{16'(a[7:0])+16'(b[7:0])}}; endmodule 
