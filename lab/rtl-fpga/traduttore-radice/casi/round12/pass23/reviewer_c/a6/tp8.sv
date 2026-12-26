
module tp8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] q=0,r=0; always_ff @(posedge (en?a[1:0]:b[1:0])) q<=q+1; assign y=q; wire g=en?a[0]:b[0]; always_ff @(posedge g) r<=r+1; assign e=r; endmodule 
