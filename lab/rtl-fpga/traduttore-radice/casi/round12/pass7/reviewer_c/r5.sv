module r5(input clk, input rst, input [7:0] a, input en, output logic [7:0] y, output logic [7:0] c, output logic [7:0] z);
  logic [7:0] st;
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = st ^ x; endfunction
  always_comb begin y = 0; if (en) y = f(a, 1); st = a; if (rst) st = 0; z = st; end
  always_ff @(posedge clk) c <= y;
endmodule
