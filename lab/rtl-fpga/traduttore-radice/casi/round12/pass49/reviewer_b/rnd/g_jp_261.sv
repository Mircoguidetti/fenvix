//C clk=2
module g_jp_261(input clk, input [32:0] a, b, input [1:0] u, input p, q, output logic [32:0] z);
  function automatic logic [32:0] f(input logic [32:0] a, b, input logic [1:0] u, input logic p, q); logic [32:0] y; y = a; if ((u != 2)) begin if (((u != 2) && q)) begin for (int i = 0; i < 4; i++) begin y = ~y; end end else begin if ((u != 2)) begin y = '0; y = ~a; y = ~y; return '1; end if ((u != 2)) begin y = '0; y = '0; y = y + y; end y = '1; end end return y; endfunction
  always_comb z = f(a, b, u, p, q);
endmodule
