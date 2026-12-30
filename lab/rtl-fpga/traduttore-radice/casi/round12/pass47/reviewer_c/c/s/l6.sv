module l6 (input logic clk, input logic [1:0] a, output logic [1:0] y);
  let two(x) = 2'(x) * 2'd2;
  function automatic logic [1:0] f(input logic [1:0] x); return x + 1; endfunction
  assign y = two(a) + f(a);
  logic q; always_ff @(posedge clk) q <= y[0];
endmodule
