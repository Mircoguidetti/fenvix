module t(input clk, input a, input i, output logic [3:0] q); logic [1:0] p; always @(posedge clk) begin p[i]<=0; if(a) p[i]<=1; end always @(posedge p[0]) q<=q+1; endmodule
