module k1(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z, output logic [3:0] w);
  logic [7:0] t; logic [1:0] step; logic [3:0] cnt; logic [3:0] i;
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = t ^ x; endfunction
  always_comb begin y = f(8'h1, 2); t = a; z = t; end
  always_comb begin step = {a[0], ~a[0]}; w = cnt ^ 4'd1; end
  always_comb begin i = 0; cnt = 0; while (i < 4) begin i = i + 4'(step); cnt = cnt + 1; end end
endmodule
