module g03(input clk, input [64:0] a, b, input signed [69:0] x, input [5:0] n, input c, output reg o1, output o2, output [31:0] o3, output reg [64:0] q, output [34:0] o4);
  reg [64:0] s; reg signed [69:0] y;
  always @* begin s = a + b; if (c) s = s - 65'd1; y = x >>> n; if (n[0]) y = -y; end
  always @(posedge clk) begin o1 <= s[64] ^ y[69]; q <= {s[63:0], s[64]}; if (s[64] && !y[69]) q <= 0; end
  assign o2 = (s[64] == y[69]) || c; assign o3 = {31'b0, s[64]} + {31'b0, y[69]}; assign o4 = y[69:35] + s[64:30];
endmodule
