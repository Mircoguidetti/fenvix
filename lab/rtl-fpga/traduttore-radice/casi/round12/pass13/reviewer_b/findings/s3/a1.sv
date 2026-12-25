module a1(input clk, input [3:0] a, input e, output logic [3:0] q, output logic [3:0] z); integer i; always @* begin z = 0; if (e) for (i=0;i<4;i=i+1) z[i] = a[3-i]; end
 always @(posedge clk) for (i=0;i<4;i=i+1) q[i] <= a[i]; endmodule
