module gg9(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] q [0:3]; 
 always @(posedge clk) begin q[0] <= #1 a; for (int i=1;i<4;i++) q[i] <= #1 q[i-1]; y <= q[a[1:0]] + $countones(a) + $bits(q); end endmodule
