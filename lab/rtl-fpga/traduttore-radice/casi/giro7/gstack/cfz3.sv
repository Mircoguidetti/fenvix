module cfz3(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  function integer f(input integer n); integer s, i; begin for (i = 0; i < n; i = i + 1) s = s + i; f = s; end endfunction
  localparam A = f(4); always_comb case (A) 0: q = d; 6: q = 2; default: q = 5; endcase
  always_ff @(posedge clk) zz <= ~zz;
endmodule
