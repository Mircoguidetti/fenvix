module e2(input clk, input [3:0] a, output reg [3:0] y, z, output reg [3:0] r); wire off = 1'b0; wire on = 1'b1;
  always @(off or on) y = a; always @(off or a) z = a; always @(posedge clk) r <= y; endmodule
