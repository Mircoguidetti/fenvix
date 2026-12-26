module leaf #(parameter ID=0)(input clk, input [3:0] a, output logic [3:0] q); always_ff @(posedge clk) q<=a+ID; endmodule
module t(input clk, input [7:0] a, output [7:0] y); 
genvar i; generate for (i=0;i<2;i=i+1) begin : g
 leaf #(.ID(i)) l(.clk(clk),.a(a[4*i+:4]),.q(y[4*i+:4])); end endgenerate endmodule
