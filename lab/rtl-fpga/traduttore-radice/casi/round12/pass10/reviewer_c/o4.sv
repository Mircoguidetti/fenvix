// the same collision with a generate block: g[0].t written as an escaped name by a flattening tool, next to a block with the same path
module o4(input clk, input [7:0] a, output logic [7:0] y, z);
 logic [7:0] \g[0].t ;
 for (genvar k = 0; k < 1; k++) begin : g logic [7:0] t; always @(posedge clk) z <= t; always @(posedge clk) t = a - 1; end
 always @(posedge clk) \g[0].t = a + 1;
 always @(posedge clk) y <= \g[0].t ;
endmodule
