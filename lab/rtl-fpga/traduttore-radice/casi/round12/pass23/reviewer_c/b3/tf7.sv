
module tf7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [-4:3] v; assign v=a; logic signed [2:0] i; assign i=b; assign y=v[i]; wire [2:0] j=b[2:0]+4; assign e=a[7-j]; endmodule 
