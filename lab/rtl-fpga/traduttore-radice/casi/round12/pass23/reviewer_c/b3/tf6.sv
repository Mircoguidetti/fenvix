
module tf6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:-4][1:0] v; assign v=a; logic signed [2:0] i; assign i=b; assign y=v[i]; wire [2:0] j=b[2:0]+4; assign e=a[2*j+:2]; endmodule 
