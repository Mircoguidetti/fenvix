module t(input clk, input a, output logic [3:0] q); logic [1:0] p; always @(posedge clk) begin p<=0; if(a) p[1]<=1; end always @(posedge p[1]) q<=q+1; endmodule
