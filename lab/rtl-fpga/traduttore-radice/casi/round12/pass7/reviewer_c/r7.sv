module r7(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] n);
  function automatic logic [1:0] sel(input [7:0] x); if (x > 100) return 1; return x[1:0]; endfunction
  always @(sel(a)) y = a;
  always_ff @(posedge clk) n <= y;
endmodule
