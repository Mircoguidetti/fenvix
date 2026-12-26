
module tp17(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] q=0,r=0; logic [1:0][1:0] v; assign v=a[3:0]; always_ff @(posedge v[1]) q<=q+1; assign y=q; wire g=a[2]; always_ff @(posedge g) r<=r+1; assign e=r; endmodule 
