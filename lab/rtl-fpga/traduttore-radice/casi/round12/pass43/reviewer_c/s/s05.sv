module s05(input clk, input en, input [9:0] a, input [31:0] d, output logic [31:0] q); // sim-model memory with associative-looking init
 logic [31:0] m[1024]; initial for (int i=0;i<1024;i++) m[i] = 32'h0; always @(posedge clk) begin if (en) m[a] = d; q = m[a]; end endmodule
