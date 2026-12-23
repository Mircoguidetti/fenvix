module fnidx2(input logic clk, input logic [3:0] i, input logic [7:0] v, output logic [1:0] y);
  function automatic logic [1:0] f(input logic [7:0] x, input logic [3:0] k); return x[k*2 +: 2]; endfunction
  always_ff @(posedge clk) y <= f(v, i);
endmodule
