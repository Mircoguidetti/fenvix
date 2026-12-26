module t(input clk, input [7:0] a, output logic [7:0] y1, y2, y3, y4, y5, y6);
  localparam logic [1:0] X = 2'b1x;
  function automatic int f(input logic [1:0] v); f = 1; while (v[0]) begin f = f + 1; if (f > 4) return f; end endfunction
  function automatic int g(input logic [1:0] v); g = 1; for (int i = 0; i < 4 && v[0]; i++) g = g + 1; endfunction
  function automatic int h(input logic [1:0] v); h = v[0] ? 3 : 4; endfunction
  function automatic int k(input logic [1:0] v); do k = 7; while (0); if (!v[0]) k = 2; endfunction
  function automatic int m(input logic [1:0] v); case (v) 2'b10: m = 1; 2'b11: m = 2; default: m = 3; endcase endfunction
  function automatic int n(input logic [1:0] v); n = 1; repeat (v) n = n * 2; endfunction
  localparam A = f(X), B = g(X), D = h(X), E = k(X), F = m(X), G = n(X);
  assign y1 = a + A; assign y2 = a + B; assign y3 = a + D; assign y4 = a + E; assign y5 = a + F; assign y6 = a + G;
endmodule
