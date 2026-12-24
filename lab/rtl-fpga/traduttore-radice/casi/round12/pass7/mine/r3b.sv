module r3b(input clk, input en, input [7:0] a, output logic [7:0] y);
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = x; endfunction
  always_latch if (en) y = f(a, 1);
endmodule
