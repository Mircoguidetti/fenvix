//C clk=2
module rh2(input clk, input rst, input en, input [7:0] d, output reg [7:0] q, output reg [7:0] n); reg l; always_latch if (!clk) l = en; wire gclk = clk & l; always_ff @(posedge gclk or posedge rst) if (rst) begin q <= 8'hA5; n <= 8'd10; end else begin q <= d; n <= n + 1; end endmodule
