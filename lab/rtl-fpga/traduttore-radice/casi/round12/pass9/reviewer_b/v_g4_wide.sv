module t(input clk, input [95:0] a, b, input [3:0] m, output logic hit, output logic [3:0] tag);
  logic [98:0] s, x, y; logic [2:0] k; assign s = x + y;
  always_ff @(posedge clk) begin x <= {m[2:0], a}; y <= {3'd7, b}; k <= m[2:0]; hit <= (s[98:96] ^ k) == 3'd5; tag <= (s[98:96] & k) == k ? 4'(s[98:96]) : 4'd9; end
endmodule
