module t(input clk, input a, output logic [3:0] q); logic p, z; always @(posedge clk) begin p<=0; if(a) {z,p}<=3; end always @(posedge p) q<=q+1; endmodule
