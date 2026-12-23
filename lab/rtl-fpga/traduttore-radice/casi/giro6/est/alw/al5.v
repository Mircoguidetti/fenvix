// lista esplicita costante, e variabile solo scritta e riletta
module al5(input clk, input a, output reg q, output reg r, output reg s);
  parameter P = 1;
  reg y, z, t, w;
  always @(P) y = 1'b1;
  always @(*) begin t = 1'b1; z = t; end
  always @(*) begin : b reg u; u = 1'b1; w = u; end
  always @(posedge clk) begin q <= y; r <= z; s <= w; end
endmodule
