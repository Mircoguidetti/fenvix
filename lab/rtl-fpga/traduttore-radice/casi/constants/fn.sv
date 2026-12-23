module fn(input logic clk, input logic [2:0] i, input logic [7:0] v, b, output logic y, output logic [7:0] z);
  function automatic logic [7:0] f(input logic [2:0] k, input logic [7:0] q); f = v[k] ? q / v : q; endfunction
  always_ff @(posedge clk) z <= f(i, b);
endmodule
