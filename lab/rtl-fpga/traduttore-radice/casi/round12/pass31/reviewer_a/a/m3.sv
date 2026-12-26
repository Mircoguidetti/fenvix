module t(input clk, input [15:0] a, output logic [15:0] y);
  localparam logic [4:0][7:0] L = 40'h0102030405;
  function automatic int sum(); sum = 0; for (int i = 0; i < 5; i++) sum += L[i]; endfunction
  localparam int M = sum(); assign y = a + M;
endmodule
