module s06(input clk, input en, input [9:0] a, input [31:0] d, output logic [31:0] q);
 logic [31:0] m[1024]; initial for (int i=0;i<1024;i++) m[i] = i*32'h9e3779b9; always @(posedge clk) begin if (en) m[a] <= d; q <= m[a]; end endmodule
