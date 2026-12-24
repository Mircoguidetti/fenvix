module g16(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  typedef struct packed {logic [3:0] p; logic [3:0] q;} t; t s; logic [3:0] g;
  function automatic [3:0] f(input [7:0] x); g = g + 1; f = x[3:0]; endfunction
  always_comb begin g = a[3:0]; s = '{p: f(a), q: 4'd1}; s = '{p: f(b), q: 4'd2}; y = s; z = {4'd0, g}; end
endmodule
