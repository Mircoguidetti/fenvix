module m(input clk, input a, output logic p); always @(posedge clk) begin p<=0; if(a) p<=1; end endmodule
module t(input clk, input a, output logic [3:0] q); wire p; m u(clk,a,p); always @(posedge p) q<=q+1; endmodule
