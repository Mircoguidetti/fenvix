// a loop that starts from the value a latch has kept: no constant number of rounds, and the time to say so must not grow
module open_loop(input [6:0] r, output reg [6:0] m);
  integer i, j;
  always @* begin for (i = 6; i > 0; i = i - 1) begin m[i] = 1'b0; for (j = j; j >= 0; j = j - 1) m[i] = m[j] | r[j]; end m[0] = 1'b0; end
endmodule
