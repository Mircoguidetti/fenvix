
module to3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [3:0] s; assign s=a; logic [15:0] z; always_comb begin z=b; z+=s**2; end assign y=z; wire [15:0] ss={12'd0,a[3:0]}; wire [15:0] q=ss*ss+b; assign e=q; endmodule 
