module q(input clk, input c, input [3:0] d, output [3:0] o, output [3:0] p);
`line 7 "@SELF@" 0
  bit [3:0]                                               r;
`line 5 "@SELF@" 0
  reg [3:0] pp = 0;
  assign o = r;
  always_ff @(posedge clk) begin if (c) r <= 4'd4; pp <= (r); end
  assign p = pp;
endmodule
