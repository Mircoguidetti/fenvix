module q(input clk, input c, input [3:0] d, output [3:0] o, output [3:0] p);
`ifdef MAI_DEFINITA
  reg [3:0] r;
`endif
`line 3 "@SELF@" 0
  reg [3:0] r;
`line 7 "@SELF@" 0
  reg [3:0] s = 0;
  always @(posedge clk) if (c) r <= 4'd4;
  always @(posedge clk) s <= d;
  assign o = r;
  assign p = s;
endmodule
