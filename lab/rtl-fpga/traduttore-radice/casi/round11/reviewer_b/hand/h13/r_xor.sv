//C clk=2
module r_xor(input clk, input [127:0] d, output reg [127:0] r); integer i; always @(posedge clk) for (i = 0; i < 128; i = i + 1) r[i] <= r[(i + 7) % 128] ^ d[i]; endmodule
