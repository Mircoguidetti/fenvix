
module tn6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [15:0] s[2]; assign s='{a[7:0]+b[7:0],-a[7:0]}; assign y={s[0],s[1]}; logic [15:0] z; assign z=-16'(a[7:0]); assign e={16'(a[7:0])+16'(b[7:0]),z}; endmodule 
