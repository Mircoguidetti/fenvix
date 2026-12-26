module sub #(parameter int N = 4)(input clk, input [15:0] a, output logic [15:0] y);
  localparam int L [N] = '{default: 3};
  function automatic int sum(input int n); sum = 0; for (int i = 0; i < N; i++) sum += L[i]; endfunction
  localparam int M = sum(0); assign y = a + M;
endmodule
module t(input clk, input [15:0] a, output logic [15:0] y, z);
  sub #(8) u(clk, a, y); sub #(3) v(clk, a, z); 
endmodule
