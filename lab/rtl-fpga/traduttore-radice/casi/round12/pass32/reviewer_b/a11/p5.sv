interface bi(input clk); logic [7:0] d=8'h11; logic v=1; endinterface
module pr(bi b, input [7:0] a); assign b.d=a, b.v=1'b0; endmodule
module p5(input clk, input [7:0] a, output logic [7:0] q, r); bi b(clk); pr p(b,a); initial r=b.v?8'h1:8'h2; always_ff @(posedge clk) begin if(b.v) q<=b.d; else q<=q+b.d; r<=r+1; end endmodule
