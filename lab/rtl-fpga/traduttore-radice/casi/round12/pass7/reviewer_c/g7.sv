module g7(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  typedef struct packed {logic [3:0] p; logic [3:0] q;} t; t s; logic [7:0] g; logic [3:0] k;
  function automatic logic [3:0] hit(input [7:0] x); k = k + 1; hit = x[3:0] ^ k; endfunction
  always_comb begin k = a[3:0]; s = '{p: hit(b), q: k}; y = s; z = {hit(a), k}; end
endmodule
