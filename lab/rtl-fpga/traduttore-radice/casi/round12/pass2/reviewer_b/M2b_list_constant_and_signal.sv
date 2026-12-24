//clk M2b clk=2
module M2b(input clk, input [3:0] a, b, output reg [3:0] y);
  wire bypass = 1'b0;
  always @(bypass or a) if (bypass) y = b; else y = ~a;   // while a stays at 0 nothing in the list has moved
endmodule
