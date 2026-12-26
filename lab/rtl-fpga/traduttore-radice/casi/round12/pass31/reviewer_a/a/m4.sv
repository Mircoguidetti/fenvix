module t(input clk, input [15:0] a, output logic [15:0] y);
  localparam int L [5] = '{1, 2, 3, 4, 5};
  function automatic int sum(input int k); sum = 0; for (int i = 0; i < 5; i++) begin sum = sum + L[i] * k; end endfunction
  localparam int M = sum(3); assign y = a + M;
endmodule
