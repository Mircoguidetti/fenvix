
module ta6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] m[4]; always_comb m='{0:a[7:0],3:b[7:0],default:8'h55}; assign y={m[0],m[1],m[2],m[3]}; assign e={a[7:0],16'h5555,b[7:0]}; endmodule 
