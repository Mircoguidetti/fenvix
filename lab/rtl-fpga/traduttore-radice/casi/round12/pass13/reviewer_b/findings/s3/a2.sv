module a2(input clk, input [3:0] a, input e, output logic [3:0] q, output logic [3:0] z); integer i; always @* begin for (i=0;i<4;i=i+1) z[i] = a[3-i]; end
 always @(posedge clk) if (e) for (i=0;i<4;i=i+1) q[i] <= a[i]; endmodule
