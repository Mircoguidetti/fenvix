//C clk=2
module r_rot(input clk, input [127:0] d, input ld, output reg [127:0] r); integer i; always @(posedge clk) if (ld) r <= d; else for (i = 0; i < 128; i = i + 1) r[i] <= r[(i + 7) % 128]; endmodule
