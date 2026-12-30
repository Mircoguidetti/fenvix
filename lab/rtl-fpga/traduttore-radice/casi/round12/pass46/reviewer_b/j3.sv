module j3 (input clk, input [1:0] op, input [7:0] a, b, output logic [7:0] q, r, output logic f);
  function automatic [7:0] g(input [1:0] o, input [7:0] x, y); logic [7:0] m; case (o) 0: m = x + y; 1: m = x - y; 2: m = x & y; endcase if (o == 3) g = x; else g = m ^ {4'd0, x[7:4]}; endfunction
  function automatic [7:0] h(input [1:0] o, input [7:0] x); logic [7:0] m; if (o[0]) m = x + 3; h = m; endfunction
  always_ff @(posedge clk) begin q <= g(op, a, b); r <= h(op, a) + b; f <= a < b; end
endmodule
