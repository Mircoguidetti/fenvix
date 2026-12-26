
module to5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [3:0] s; assign s=a; logic [15:0] z; assign z=en?s**2:b; assign y=z; wire [15:0] ss={12'd0,a[3:0]}; wire [15:0] q=en?ss*ss:b; assign e=q; endmodule 
