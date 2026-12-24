module fnidx(input logic clk, input logic [2:0] i, input logic [7:0] v, output logic y, output logic zz);
  function automatic logic f(input logic [2:0] k); return v[k]; endfunction
  assign y = f(i);
  always_ff @(posedge clk) zz <= ~zz;
endmodule
