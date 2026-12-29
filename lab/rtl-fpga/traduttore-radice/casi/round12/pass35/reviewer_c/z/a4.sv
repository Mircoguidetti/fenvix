interface I; logic p; endinterface
module t(input clk, input a, output logic [3:0] q); I x(); always @(posedge clk) begin x.p<=0; if(a) x.p<=1; end always @(posedge x.p) q<=q+1; endmodule
