module l9(input clk, input we, input [15:0] k, h, g, input [7:0] d, output reg [7:0] y);
reg [7:0] m [2];
always_latch if (!clk && we) begin if (k == h + g) m[0] = d; if (h == (g ^ k)) m[1] = d; end
always_ff @(posedge clk) y <= m[0] ^ m[1];
endmodule
