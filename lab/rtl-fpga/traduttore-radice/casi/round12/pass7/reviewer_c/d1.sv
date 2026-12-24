module d1(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] c);
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = c ^ x; endfunction
  always_ff @(posedge clk) begin c <= c + a; y <= f(a,2); end
endmodule
