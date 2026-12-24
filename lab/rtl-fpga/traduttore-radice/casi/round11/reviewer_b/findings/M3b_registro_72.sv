//C clk=2
module r_72(input clk, input [71:0] d, output reg [71:0] r); integer i; always @(posedge clk) for (i = 0; i < 72; i = i + 1) r[i] <= r[(i + 7) % 72] ^ d[i]; endmodule
