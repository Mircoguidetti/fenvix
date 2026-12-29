module t(input clk, input a, output logic [3:0] q); logic [1:0] p; always @(posedge clk) begin p[1]<=0; p[0] <= a; if(a) p<=3; end always @(posedge p[1]) q<=q+1; endmodule
