module r2(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] c);
  function automatic f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1); else f = c[1] ^ x[0]; endfunction
  always_ff @(posedge clk) c <= c + a;
  wire k = f(a, 1) & c[2];
  always_ff @(posedge k) y <= a;
endmodule
