module leaf(input clk, input [3:0] a, output logic [3:0] q); parameter N=1; always_ff @(posedge clk) q<=a+N; endmodule
module t(input clk, input [7:0] a, output [7:0] y); 
for (genvar i=0;i<2;i++) begin : g
 leaf #(.N(i+1)) l(.clk,.a(a[4*i+:4]),.q(y[4*i+:4])); end endmodule
