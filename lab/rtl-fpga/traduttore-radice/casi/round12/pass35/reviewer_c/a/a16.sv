module t(input clk, input a, input [1:0] i, output logic [3:0] q); logic [3:0] p; always @(posedge clk) begin p<=0; p[i]<=1; end always @(posedge p[1]) q<=q+1; endmodule
