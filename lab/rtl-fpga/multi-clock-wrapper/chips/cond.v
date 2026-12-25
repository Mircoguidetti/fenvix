// for -D: the chip changes with the value of STEP, and with ADD defined or not
module cond(input clk, input rst, input [7:0] d, output reg [7:0] q);
  reg [7:0] s = 0;
  always @(posedge clk) begin
    if (rst) s <= 0; else s <= s + `STEP;
`ifdef ADD
    q <= s + d;
`else
    q <= s ^ d;
`endif
  end
endmodule
