module t(input clk, input a, output logic [3:0] q); logic p[2]; always @(posedge clk) begin for (int k=0;k<2;k++) p[k]<=0; if(a) p[1]<=1; end always @(posedge p[1]) q<=q+1; endmodule
