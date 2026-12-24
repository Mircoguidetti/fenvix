module l4(input clk, input [3:0] a, input rst, output logic [3:0] z, output logic [3:0] q);
  logic [3:0] o;
  function automatic [3:0] g(input [3:0] x); /* verilator no_inline_task */ g = x + q; endfunction
  always_ff @(posedge clk) o = g(a);
  always_ff @(posedge clk) q <= o;
  assign z = o;
endmodule
