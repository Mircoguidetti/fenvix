module t #(parameter N = 0) (input clk, input [1:0] s, input [7:0] a, output logic [7:0] y);
  logic [7:0] m [4]; logic [7:0] v; logic [3:0][7:0] k;
  function automatic [7:0] f(input [7:0] x); return x + 1; endfunction
  always_comb begin y = a; if (N > 0) v = a; case (v[1:0]) 0: y = 1; default: y = 2; endcase end
endmodule
