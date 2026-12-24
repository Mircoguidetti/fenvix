//clk M3d clk=2
module M3d(input clk, input we, input [1:0] i, input [7:0] d, output [7:0] o);
  reg [31:0] q; reg [7:0] y;
  wire bypass = 1'b1;
  always @(bypass) if (bypass) y = 8'd6; else y = d;   // -O0 gives 0: nobody says it
  always @(posedge clk) if (we) q[i*8 +: 8] <= d;      // false note
  assign o = q[7:0] ^ y;
endmodule
