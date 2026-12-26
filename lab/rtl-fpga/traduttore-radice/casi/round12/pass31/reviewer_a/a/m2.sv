module t(input clk, input [15:0] a, output logic [15:0] y);
  localparam logic [4:0] L = 5'b10110;
  function automatic int sum(input int n); sum = 0; for (int i = 0; i < 5; i++) sum += L[i]; endfunction
  localparam int M = sum(0); assign y = a + M;
endmodule
