module r6(input clk, input [7:0] a, output logic [7:0] y);
  function automatic logic valid(input [7:0] x); valid = x > 8'd100 && x[0]; endfunction
  always_ff @(posedge clk iff valid(a)) y <= a;
endmodule
