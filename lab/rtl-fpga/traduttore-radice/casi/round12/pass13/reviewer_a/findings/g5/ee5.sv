module ee5(input clk, en, input [3:0] a, output logic [3:0] q, output logic [7:0] n, output logic [3:0] w);
 integer i; always @* begin q = 0; if (en) for (i=0;i<4 && a[i];i=i+1) q[i] = a[3-i]; end
 always @(posedge clk) begin for (i=0;i<4;i=i+1) if (a[i]) n[i] <= en; end
 always @(negedge clk) begin if (en) begin i = a; w <= i; end end
 wire [3:0] c; genvar g; assign c[0] = a[0]; generate for (g=1;g<4;g=g+1) begin:l assign c[g] = c[g-1] ^ a[g]; end endgenerate assign n[7:4] = 0;
endmodule
