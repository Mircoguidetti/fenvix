module t(input clk, input a, output logic [3:0] q); logic p[0:1]; always @(posedge clk) begin p[0]<=0; if(a) p[0]<=1; end always @(posedge p[0]) q<=q+1; endmodule
