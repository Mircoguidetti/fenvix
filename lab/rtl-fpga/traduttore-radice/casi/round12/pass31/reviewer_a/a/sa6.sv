module t(input clk, input [15:0] a, output logic [15:0] y);
  localparam int L [5] = '{1, 2, 3, 4, 5};
  function automatic int total(input int k); total = 0; for (int i = 0; i < k; i++) total += L[i]; endfunction
  localparam int T = total(6); assign y = a + T;
endmodule
