module cfy3(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  function integer cnt(input [7:0] m); integer i; begin for (i = 0; i < 8; i = i + 1) if (m[i]) cnt = cnt + 1; end endfunction
  parameter M = 8'h0f; generate if (cnt(M) > 2) assign q = d + 1; else assign q = d - 1; endgenerate
  always_ff @(posedge clk) zz <= ~zz;
endmodule
