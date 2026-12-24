module r3(input clk, input [7:0] a, input en, output logic [7:0] y, output logic [7:0] c);
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = c ^ x; endfunction
  always_ff @(posedge clk) c <= c + a;
  always_latch if (en) y = f(a, 1) + c;
endmodule
