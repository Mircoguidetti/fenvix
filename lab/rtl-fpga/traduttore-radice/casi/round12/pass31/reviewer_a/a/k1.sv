module t(input clk, input [15:0] a, output logic [15:0] y1, y2, y3, y4, y5, y6, y7, y8);
  localparam logic [7:0] T = 8'b0110_1100; localparam int L [5] = '{3, 1, 4, 1, 5};
  function automatic int f1(input logic [7:0] v); int i; i = 7; while (i >= 0 && !v[i]) i--; return i; endfunction
  function automatic logic [15:0] f2(input logic [15:0] v); for (int i = 15; i >= 0; i--) f2[i] = i > 0 ? v[i] ^ v[i-1] : v[0]; endfunction
  function automatic int f3(input int n); f3 = 0; for (int i = 0; i < n; i++) if (i < 5) f3 += L[i]; endfunction
  function automatic logic [7:0] f4(input logic [7:0] v); logic [7:0] r; r = v; for (int i = 0; i < 8; i++) begin if (i + 1 < 8) r[i] = v[i + 1]; else r[i] = v[0]; end return r; endfunction
  function automatic logic [15:0] f5(input int p); logic [15:0] m; m = 16'h8000; for (int i = 0; i < p; i++) m = {m[0] ^ m[3], m[15:1]}; return m; endfunction
  function automatic int f6(input logic [7:0] v); for (int i = 0; i < 8; i++) if (v[i]) return i; return -1; endfunction
  function automatic logic [15:0] f7(input logic [3:0] k); logic [15:0] tab [16]; for (int i = 0; i < 16; i++) tab[i] = i * i; return tab[k] + tab[15 - k] + tab[k ^ 4'd1]; endfunction
  function automatic logic [7:0] f8(input logic [7:0] v); logic [2:0] j; f8 = 0; for (int i = 0; i < 8; i++) begin j = i * 3; f8[j] = v[i[2:0]]; f8[7 - j] = f8[7 - j] ^ v[(i + 3) % 8]; end endfunction
  localparam A = f1(T), B = f1(0); localparam logic [15:0] C = f2(16'h1234); localparam D = f3(8); localparam logic [7:0] E = f4(T); localparam logic [15:0] F = f5(20); localparam G = f6(T); localparam logic [15:0] H = f7(9); localparam logic [7:0] I = f8(T);
  assign y1 = a + A + B; assign y2 = a ^ C; assign y3 = a + D; assign y4 = a ^ E; assign y5 = a ^ F; assign y6 = a + G; assign y7 = a ^ H; assign y8 = a ^ I;
endmodule
