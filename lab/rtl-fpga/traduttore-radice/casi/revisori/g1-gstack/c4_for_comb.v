module q(input clk, input [7:0] x, output reg [3:0] o0);
  reg [3:0] n; integer i;
  always @* begin n = 0; for (i = 0; i < 8; i = i + 1) n = n + {3'd0, x[i]}; end
  always @(posedge clk) o0 <= n;
endmodule
