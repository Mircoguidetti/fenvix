module a3(input clk, input [3:0] a, input e, output logic [3:0] q, output logic [3:0] z); integer i; always @* begin z=0; if (e) for (i=0;i<4;i=i+1) if (a[i]) z = i; end
 always @(posedge clk) begin q <= 0; if (a[0]) for (i=3;i>=0;i=i-1) if (a[i]) q <= i; end endmodule
