module q(input clk, input s, input [3:0] a, output [3:0] o);
  reg [3:0] t; reg r = 0; reg [2:0] c = 0; reg [3:0] tq = 0;
  always @* t = s ? a : 4'bx;
  always @(posedge clk) begin r <= tq[0] ^ tq[1]; tq <= t; c <= c + 1; end
  assign o = {c, r};
endmodule
