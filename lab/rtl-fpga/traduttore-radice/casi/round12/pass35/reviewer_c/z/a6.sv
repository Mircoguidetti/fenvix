module t(input clk, input a, input [3:0] d, output logic [3:0] q); logic [3:0] p; always @(posedge clk) begin p<=0; if(a) p<=d; end always @(posedge (p == 0)) q<=q+1; endmodule
