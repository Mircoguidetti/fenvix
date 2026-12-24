//clk M3b clk=2
module M3b(input clk, input we, input [1:0] i, input [7:0] d, output reg [31:0] q);
  always @(posedge clk) if (we) q[i*8 +: 8] <= d;   // i*8 is 24 at most: bits 24..31 are the last ones
endmodule
