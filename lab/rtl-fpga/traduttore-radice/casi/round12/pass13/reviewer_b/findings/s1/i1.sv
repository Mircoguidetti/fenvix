module i1(input clk, input [3:0] a, output logic [3:0] q, output logic [3:0] z); integer i; always @(posedge clk) begin for (i=0;i<4;i=i+1) q[i] <= a[3-i]; end
 always @(i) z = a; endmodule
