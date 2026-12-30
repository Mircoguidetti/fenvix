// two names x that have nothing to do with each other: the argument of a `let`, and the one of a function in a class
virtual class sat #(parameter int W = 8); static function logic [W-1:0] of(input logic [W:0] x); return x[W] ? '1 : x[W-1:0]; endfunction endclass
module f4_let (input logic clk, input logic [7:0] a, b, output logic [7:0] y);
  let twice(x) = 8'(x) * 8'd2;
  logic [7:0] x;
  assign x = sat#(8)::of(a + b);
  always_ff @(posedge clk) y <= twice(x);
endmodule
