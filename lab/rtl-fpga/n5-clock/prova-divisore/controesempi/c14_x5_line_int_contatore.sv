module q(input clk, input c, output [3:0] o, output [3:0] p);
`line 7 "@SELF@" 0
  int                                                      n;
`line 5 "@SELF@" 0
  reg [3:0] pp = 0;
  assign o = n[3:0];
  always_ff @(posedge clk) begin if (c) n <= n + 1; pp <= (n) == 3 ? 4'd1 : 4'd0; end
  assign p = pp;
endmodule
