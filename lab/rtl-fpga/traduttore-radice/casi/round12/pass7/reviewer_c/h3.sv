module h3(input clk, input [7:0] a, input en, b, output logic [7:0] y, output logic [7:0] c, output logic [7:0] w);
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = c ^ x; endfunction
  always_ff @(posedge clk) begin if (b) begin y <= f(a,2); w <= c; end else begin c = c + a; w <= a; end if (en) y <= a; else y <= f(8'd3, 1); end
endmodule
