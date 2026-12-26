
module tp6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] q=0,r=0; wire [1:0] v=a[1:0]; always_ff @(posedge (a[1:0] & b[1:0])) q<=q+1; assign y=q; wire g=a[0]&b[0]; always_ff @(posedge g) r<=r+1; assign e=r; endmodule 
