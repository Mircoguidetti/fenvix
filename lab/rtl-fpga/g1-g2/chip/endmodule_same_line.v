// round 26 (external, LOW): `endmodule module TOP` on one line, then an `unconnected_drive
module riga_sub(input [7:0] a, output [7:0] y); assign y = a; endmodule module riga(input clk, input [7:0] d, input e, output reg [7:0] q);
  wire [7:0] dd;
  riga_sub u(.a(d), .y(dd));
  initial q = 0;
  always @(posedge clk) q <= dd + {7'b0, e};
endmodule
`unconnected_drive pull1
module riga_altro(input x); endmodule
