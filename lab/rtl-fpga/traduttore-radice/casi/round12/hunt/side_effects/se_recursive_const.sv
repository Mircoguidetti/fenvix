module se_recursive_const(input clk, input [7:0] a, output [31:0] q);
  function automatic integer fact(input integer n); return n <= 1 ? 1 : n * fact(n - 1); endfunction
  localparam F = fact(6); assign q = F + a;
endmodule
