// round 29 (gstack, MEDIUM: an ifdef on a macro call through another macro; genera.py must stop)
// an `ifdef on a macro whose body is a macro call that pastes its argument (the tested name is written nowhere)
`define USE(x) x``_ON
`define SEL `USE(FAST)
`define P `ifdef `SEL 8'd2 `else 8'd1 `endif
module ic(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `P;
endmodule
`undef P
`undef SEL
`undef USE
