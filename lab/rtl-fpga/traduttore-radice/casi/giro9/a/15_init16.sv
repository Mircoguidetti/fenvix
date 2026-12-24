// @ init16 - clk=2
module init16(input clk, input we, input [15:0] a, input [31:0] d, output reg [31:0] q); reg [31:0] m [0:65535]; integer i; initial for (i = 0; i < 65536; i = i + 1) m[i] = 0; always @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end endmodule
