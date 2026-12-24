//C clk=2
module r_64(input clk, input [63:0] d, output reg [63:0] r); integer i; always @(posedge clk) for (i = 0; i < 64; i = i + 1) r[i] <= r[(i + 7) % 64] ^ d[i]; endmodule
