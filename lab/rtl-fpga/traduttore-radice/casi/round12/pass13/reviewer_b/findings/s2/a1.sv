module a1(input clk, input [3:0] a, input e, output logic [3:0] q, z, y); integer i; logic [3:0] n;
 always @(posedge clk) begin for (i=0;i<4;i=i+1) if (e) q[i] <= a[3-i]; end
 always @(posedge clk) begin if (e) begin i = a; n <= n + i; end end
 always @(negedge clk) begin i = 2; z[i] <= a[0]; end assign y = n; endmodule
