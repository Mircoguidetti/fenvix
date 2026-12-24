module h4(input clk, input [7:0] a, input en, b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] t;
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = t ^ x; endfunction
  always_comb begin t = a; if (en) t = a + 5; if (b) y = f(8'd3, 2); else y = 0; z = 1; end
endmodule
