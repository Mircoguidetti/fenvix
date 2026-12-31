//C clk=2
module g_jp_159(input clk, input [3:0] a, b, input [1:0] u, input p, q, output logic [3:0] z);
  function automatic logic [3:0] f(input logic [3:0] a, b, input logic [1:0] u, input logic p, q); logic [3:0] y; y = a; if (a[0] && q) begin if (p && u[0]) begin if (q) begin y = y + b; y = y; end y = y; if (a[0]) begin y = ~y; y = y ^ a; return y; end else begin y = y + 4'd1; end return ~y; end else begin for (int i = 0; i < 3; i++) begin y = b + 4'(i); y = ~y; y = y; end end end y = y ^ b; return y; endfunction
  always_comb z = f(a, b, u, p, q);
endmodule
