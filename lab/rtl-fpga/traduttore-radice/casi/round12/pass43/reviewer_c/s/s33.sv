module s33(input clk, input wr, input [4:0] wa, input [7:0][31:0] wd, input [7:0] ra, output logic [31:0] rd); // asymmetric memory
 logic [31:0] m [256]; always_ff @(posedge clk) begin if (wr) for (int i=0;i<8;i++) m[{wa, 3'(i)}] <= wd[i]; rd <= m[ra]; end endmodule
