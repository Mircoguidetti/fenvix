module am2(input clk, input a, output reg r);
  reg w;
  always @(*) begin : b reg u; u = 1'b1; w = u; end
  always @(posedge clk) r <= w ^ a;
endmodule
