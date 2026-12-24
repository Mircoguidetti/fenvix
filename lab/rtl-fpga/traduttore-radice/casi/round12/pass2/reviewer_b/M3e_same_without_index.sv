//clk M3e clk=2
module M3e(input clk, input we, input [1:0] i, input [7:0] d, output [7:0] o);
  reg [31:0] q; reg [7:0] y;
  wire bypass = 1'b1;
  always @(bypass) if (bypass) y = 8'd6; else y = d;
  always @(posedge clk) if (we) case (i) 0: q[7:0] <= d; 1: q[15:8] <= d; 2: q[23:16] <= d; 3: q[31:24] <= d; endcase
  assign o = q[7:0] ^ y;
endmodule
