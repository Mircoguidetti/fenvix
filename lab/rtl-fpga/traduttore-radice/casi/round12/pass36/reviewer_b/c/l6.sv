// a clock gate whose enable is a comparison
module l6(input clk, input [31:0] k, h, input [7:0] d, output reg [7:0] q);
reg l; wire hit = k * h == {h[7:0], k[31:8]} + 32'h1357;
always_latch if (!clk) l = hit;
wire g = clk & l;
always_ff @(posedge g) q <= d;
endmodule
