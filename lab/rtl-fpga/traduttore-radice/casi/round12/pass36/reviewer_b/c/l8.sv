module l8(input clk, input we, input [31:0] k, h, input [7:0] d, output reg [7:0] y);
reg [7:0] m;
always_latch if (!clk && we && k == (h ^ {h[15:0], h[31:16]}) + 32'h1357) m = d;
always_ff @(posedge clk) y <= m;
endmodule
