module whole_argument(input clk, input s, input [0:0] a, input [1:0] b, input [7:0] d, output reg [7:0] y, output reg [7:0] z, output reg [7:0] w);
  typedef logic [7:0] four [4]; logic [7:0] m [2][4]; four n, k, u;
  function automatic [7:0] sum(input four x, input [1:0] i); /* verilator no_inline_task */ return x[0] + x[i]; endfunction
  function automatic four turn(input four x); /* verilator no_inline_task */ for (int i = 0; i < 4; i++) turn[i] = x[3 - i] + 1; endfunction
  function automatic void both(input four x, output four p, inout four q); /* verilator no_inline_task */ p = x; q[0] = x[1]; endfunction
  always_ff @(posedge clk) begin m[a][b] <= d; n[b] <= d ^ 8'h55; k <= turn(n); y <= sum(m[a], b); z <= sum(s ? m[0] : n, b); w <= sum('{d, 8'd1, 8'd2, d}, b) + u[b]; both(n, u, u); end
endmodule
