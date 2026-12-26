module t(input clk, input [15:0] a, output logic [15:0] y);
  localparam int W [6] = '{8, 4, 2, 16, 32, 1};
  function int mx; input int dummy; integer i; begin mx = 0; for (i = 0; i < 6; i = i + 1) if (W[i] > mx) mx = W[i]; end endfunction
  localparam int M = mx(0); assign y = a + M;
endmodule
