`define K 4'd6
`define K 4'd7
`undef Z
module q(input clk, input we, input [3:0] a, output reg [3:0] o);
  reg [3:0] h = `K;
`undefineall
`ifdef K
  always @(posedge clk) if (we) h <= 4'd1;
`else
  always @(posedge clk) if (we) h <= 4'd7;
`endif
  always @(posedge clk) o <= h ^ a;
endmodule
