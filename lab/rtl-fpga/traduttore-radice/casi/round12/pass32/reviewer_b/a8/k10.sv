module k10(input clk, input [7:0] a, output logic [7:0] y); logic m[0:1]='{1,0}; assign m[1]=clk; logic [7:0] r; initial r=m[0]; always_ff @(posedge m[1]) begin r<=r+a; y<=r+m[0]; end endmodule
