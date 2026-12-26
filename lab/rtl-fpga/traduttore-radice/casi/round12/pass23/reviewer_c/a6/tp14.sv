
module tp14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] q=0,r=0; always_ff @(posedge clk iff {a[1],a[0]}) q<=q+1; assign y=q; always_ff @(posedge clk) if(a[1:0]!=0) r<=r+1; assign e=r; endmodule 
