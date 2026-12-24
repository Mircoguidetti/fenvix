module r3_nota(input clk, input [31:0] d, input [3:0] i, input [7:0] a, input e, output [31:0] o);
 logic [31:0] g; always @(posedge clk) begin g[{1'b0,i}] = d[0]; if (e) g[3:0] = a[3:0]; end always @(posedge clk) g[31:16] = d[31:16]; assign o = g;
endmodule
