module sub #(parameter int N = 5, parameter int L [5] = '{1, 2, 3, 4, 5})(input clk, input [15:0] a, output logic [15:0] y);
  function automatic int total(input int k); total = 0; for (int i = 0; i < k; i++) total += L[i]; endfunction
  localparam int T = total(N); logic [T-1:0] sr; always_ff @(posedge clk) sr <= {sr[T-2:0], a[0]}; assign y = sr[T-1 -: 8] + a;
endmodule
module t(input clk, input [15:0] a, output logic [15:0] y, z);
  sub u(clk, a, y); sub #(3, '{4, 8, 9, 1, 1}) v(clk, a, z);
endmodule
