module sub #(parameter int N = 4, parameter logic [N-1:0][7:0] L = '1)(input clk, input [15:0] a, output logic [15:0] y);
  function automatic int sum(input int n); sum = 0; for (int i = 0; i < N; i++) sum += L[i]; endfunction
  localparam int M = sum(0); assign y = a + M;
endmodule
module t(input clk, input [15:0] a, output logic [15:0] y, z);
  sub #(8, 64'h123456789abcdef) u(clk, a, y); sub #(3, 24'h102030) v(clk, a, z);
endmodule
