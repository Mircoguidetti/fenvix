
module tp16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] q=0,r=0; wire [2:0] v=a[2:0]; always_ff @(posedge v[2:1]) q<=q+1; assign y=q; wire g=a[1]; always_ff @(posedge g) r<=r+1; assign e=r; endmodule 
