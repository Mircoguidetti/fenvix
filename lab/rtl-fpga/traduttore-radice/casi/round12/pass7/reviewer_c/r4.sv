module r4(input clk, input [7:0] a, input en, output logic [7:0] y, output logic [7:0] c, output logic [7:0] z);
  logic [7:0] w;
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = w ^ x; endfunction
  assign w = a + 5;
  always_ff @(posedge clk) begin c <= f(a, 1); end
  always_ff @(posedge clk) begin z = a; y <= f(z, 2) + z; end
endmodule
