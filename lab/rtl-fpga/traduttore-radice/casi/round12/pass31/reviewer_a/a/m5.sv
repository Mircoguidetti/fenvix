module t(input clk, input [15:0] a, output logic [15:0] y);
  localparam int L [5] = '{1, 2, 3, 4, 5};
  function automatic int mx(input int k); mx = L[0]; for (int i = 1; i < 5; i++) if (L[i] > mx) mx = L[i]; endfunction
  localparam int M = mx(3); assign y = a + M;
endmodule
