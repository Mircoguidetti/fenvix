module fnidx3(input logic clk, input logic [2:0] i, input logic [7:0] v, output logic y, output logic zz);
  function f; input [2:0] k; begin f = v[k]; end endfunction
  assign y = f(i);
  always_ff @(posedge clk) zz <= ~zz;
endmodule
