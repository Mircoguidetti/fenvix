module nn6(input clk, input [7:0] a, output logic [7:0] y); wire z = 0; wire [3:0] n = z ? 4 : 8; logic [7:0] m [0:15]; integer i; initial for (i=0;i<n;i=i+1) m[i] = i + 1;
 always @(posedge clk) begin y <= m[a[3:0]]; m[a[7:4]] <= a; end endmodule
