module r3_giusto(input clk, input [127:0] d, input [5:0] i, input [7:0] a, input e, output [127:0] o);
 logic [127:0] g; for (genvar k=0;k<2;k++) always @(posedge clk) begin g[k*64+i] = d[k]; end assign o = g;
endmodule
