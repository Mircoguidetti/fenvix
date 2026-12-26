module t(input clk, input [15:0] a, output logic [15:0] y);
  localparam int N = 5; localparam int L [N] = '{1, 2, 3, 4, 5};
  function automatic int sum(input int n); int s; s = 0; for (int i = 0; i < n; i++) s = s + L[i]; return s; endfunction
  localparam int M = sum(N); assign y = a + M;
endmodule
