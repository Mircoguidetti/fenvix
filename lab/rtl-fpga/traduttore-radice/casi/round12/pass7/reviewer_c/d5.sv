module d5(input clk, input [7:0] a, input en, output logic [7:0] y, output logic [7:0] c, output logic [7:0] w);
  logic [7:0] t;
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = t ^ x; endfunction
  always_ff @(posedge clk) begin c <= c + a; end
  assign t = c + 3;
  always_comb begin y = f(a,2); w = en ? t : 8'd3; end
endmodule
