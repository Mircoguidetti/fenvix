module c2(input clk, en, input [3:0] a, output logic [3:0] q, r);
  function automatic logic f(input logic x); return x ^ en; endfunction
  always_ff @(posedge clk iff f(a[0])) q <= q + a;
  always_ff @(posedge clk iff (a[1] ? en : a[2])) r <= r + a;
endmodule
