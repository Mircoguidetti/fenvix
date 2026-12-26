
module ta10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] p[2]; always_comb '{p[0],p[1]}='{a[3:0],a[7:4]}; assign y={p[0],p[1]}; assign e={a[3:0],a[7:4]}; endmodule 
