
module tf19(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] v[2:-1]; assign v='{1,2,3,4}; logic signed [2:0] i; assign i=b[1:0]==3?-1:b[1:0]; assign y=v[i]; assign e=b[1:0]==3?4:3-b[1:0]; endmodule 
