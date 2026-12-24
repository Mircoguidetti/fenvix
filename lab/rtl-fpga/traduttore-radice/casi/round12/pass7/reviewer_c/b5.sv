module b5(input clk, input [7:0] a, output logic [7:0] y);
  logic [7:0] g;
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else begin g = g + 1; f = x ^ g; end endfunction
  always_ff @(posedge clk) begin g = a; y <= g + (a[0] ? f(a, 2) : f(a, 1)); end
endmodule
