
module tp2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] q=0,r=0; struct packed {logic h,l;} v; assign v=a[1:0]; always_ff @(posedge v) q<=q+1; assign y=q; always_ff @(posedge v.l) r<=r+1; assign e=r; endmodule 
