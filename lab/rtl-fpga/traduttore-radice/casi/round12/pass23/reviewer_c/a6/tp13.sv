module x13(input [1:0] c, output logic [3:0] q); initial q=0; always_ff @(posedge c) q<=q+1; endmodule
module tp13(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] r=0; wire [3:0] q; x13 u({a[1],a[0]},q); assign y=q; wire g=a[0]; always_ff @(posedge g) r<=r+1; assign e=r; endmodule 
