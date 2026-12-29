module t(input clk, input a, input b, output logic [3:0] q); logic [1:0] p; always @(posedge clk) begin p[0]<=0; p[1] <= b; if(a) p[0]<=1; end wire w = p[0]; always @(posedge w) q<=q+1; endmodule
