module uic2(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  function automatic int sz(input int n); sz = 1; unique if (n > 4) sz = 8; else if (n > 2) sz = 4; endfunction
  parameter N = 6; if (sz(N) == 8) assign q = d + 1; else assign q = d - 1;
  always_ff @(posedge clk) zz <= ~zz;
endmodule
