// open-drain pad with an active high phase: drive 0, release, or drive 1
module pad(input clk, input oe_n, input d, output io, output reg q);
  reg low = 0; initial q = 0;
  always @(posedge clk) begin low <= ~d; q <= d; end
  assign io = low ? 1'b0 : oe_n ? 1'bz : 1'b1;
endmodule
