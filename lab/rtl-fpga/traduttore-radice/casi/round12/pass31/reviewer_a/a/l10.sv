module sub #(parameter int N = 4)(input clk, input [15:0] a, output logic [15:0] y);
  localparam int L [8] = '{1,2,3,4,5,6,7,8};
  function automatic int sum(input int n); sum = 0; for (int i = 0; i < n; i++) sum += L[i]; endfunction
  localparam int M = sum(N); assign y = a + M;
endmodule
module t(input clk, input [15:0] a, output logic [15:0] y, z);
  sub #(8) u(clk, a, y); sub #(3) v(clk, a, z);
endmodule
