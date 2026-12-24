// packed local: only a part written, other part read
module u3(input clk, input [1:0] i, input [7:0] a,b, output logic [7:0] q, output logic [7:0] y, output logic [7:0] z);
  function automatic [7:0] f(input [7:0] x); logic [7:0] t; t[3:0]=x[3:0]; f = t; endfunction
  function automatic [7:0] g(input [7:0] x); g[3:0]=x[3:0]; endfunction
  always_ff @(posedge clk) q <= f(a);
  always_comb y = f(b);
  always_ff @(posedge clk) z <= g(a);
endmodule
