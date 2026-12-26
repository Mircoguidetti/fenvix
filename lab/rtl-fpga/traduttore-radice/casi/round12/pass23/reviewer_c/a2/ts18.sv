
module ts18(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef logic [7:0] T; if(1) begin:g T w; typedef logic [3:0] T; assign w=a; assign y=w; end assign e=a[7:0]; endmodule 
