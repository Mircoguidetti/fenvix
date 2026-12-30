module sub (input logic [3:0] x, output logic [3:0] y); assign y = x; endmodule
module le3 (input logic clk, input logic [3:0] a, output logic [3:0] y);
  function automatic logic [3:0] f(input logic [3:0] x); return x + 1; endfunction
  let dbl(x) = 4'(x) * 4'd2;
  logic [3:0] x;
  always_ff @(posedge clk) x <= f(a);
  sub s (.x(dbl(x)), .y(y));
endmodule
