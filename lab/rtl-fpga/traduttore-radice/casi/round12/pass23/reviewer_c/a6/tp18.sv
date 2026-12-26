
module tp18(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] q=0,r=0; wire [69:0] v={b,b,b,b,a[1:0]}; always_ff @(posedge v) q<=q+1; assign y=q; wire g=a[0]; always_ff @(posedge g) r<=r+1; assign e=r; endmodule 
