// the usual recursive function with two calls
module t(input clk, input [2:0] a, output logic [7:0] y);
  function automatic logic [7:0] fib(input logic [2:0] n);
    if (n < 2) return 8'(n);
    return fib(n - 3'd1) + fib(n - 3'd2);
  endfunction
  always_ff @(posedge clk) y <= fib(a);
endmodule
