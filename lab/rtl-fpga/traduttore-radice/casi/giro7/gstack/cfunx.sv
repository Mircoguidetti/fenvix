module cfunx(input logic clk, input logic [7:0] d, output logic [15:0] q, output logic zz);
  function integer f(input integer n); integer s, i; begin for (i = 0; i < n; i = i + 1) s = s + i; f = s; end endfunction
  localparam A = f(4); assign q = d + A;
  always_ff @(posedge clk) zz <= ~zz;
endmodule
