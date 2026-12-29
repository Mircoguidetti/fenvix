module t(input clk, input a, input b, output logic [3:0] q); logic p; always @(posedge clk) begin if (b) p<=0; if(a) p<=1; end always @(posedge p) q<=q+1; endmodule
