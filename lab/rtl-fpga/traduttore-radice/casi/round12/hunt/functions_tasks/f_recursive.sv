module f_recursive(input clk, input [15:0] d, output [4:0] o, output [15:0] f);
  function automatic [4:0] pc(input [15:0] x, input int n); if (n == 1) return {4'b0, x[0]}; return pc(x, n / 2) + pc(x >> (n / 2), n / 2); endfunction
  function automatic [15:0] fact(input int n); return n <= 1 ? 16'd1 : 16'(n) * fact(n - 1); endfunction
  assign o = pc(d, 16); assign f = fact(5) ^ d;
endmodule
