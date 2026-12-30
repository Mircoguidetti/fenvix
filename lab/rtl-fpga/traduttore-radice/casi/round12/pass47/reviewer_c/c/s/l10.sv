virtual class sat #(parameter int W = 8); static function logic [W-1:0] of(input logic [W:0] x); return x[W] ? '1 : x[W-1:0]; endfunction endclass
interface i7 (input logic clk); logic [7:0] d; endinterface
module l10 (input logic clk, input logic [7:0] a, b, output logic [7:0] y);
  let twice(x) = 8'(x) * 8'd2;
  i7 x (.clk);
  assign x.d = sat#(8)::of(a + b);
  always_ff @(posedge clk) y <= twice(x.d);
endmodule
