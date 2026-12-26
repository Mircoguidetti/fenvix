
module tp15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] q=0,r=0; always_ff @(posedge {{a[1]},a[0]} or posedge clk) q<=q+1; assign y=q; wire g=a[0]; always_ff @(posedge g or posedge clk) r<=r+1; assign e=r; endmodule 
