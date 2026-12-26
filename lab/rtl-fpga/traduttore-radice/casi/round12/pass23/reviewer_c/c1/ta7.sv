
module ta7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0][7:0] m; always_comb m='{0:a[7:0],3:b[7:0],default:8'h55}; assign y=m; assign e={b[7:0],16'h5555,a[7:0]}; endmodule 
