//C clk=2
module r_rev(input clk, input [127:0] d, output reg [127:0] r); integer i; always @(posedge clk) for (i = 0; i < 128; i = i + 1) r[i] <= r[127 - i] ^ d[i]; endmodule
