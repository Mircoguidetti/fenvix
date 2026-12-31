//C clk=2
module g_jp_20699(input clk, input [3:0] a, b, input [1:0] u, input p, q, output logic [3:0] z);
  function automatic logic [3:0] f(input logic [3:0] a, b, input logic [1:0] u, input logic p, q); logic [3:0] y; y = a; y = ~a; if ((u != 2)) begin if ((u != 2)) begin y = '0; y = '0; end else begin if (((u != 2) || (u == 2))) begin y = y ^ a; end else begin y = '0; y = y + 4'd1; y = ~y; end if (((u != 2) || u[0])) begin y = y + 4'd1; y = '1; y = ~b; return '1; end end end return y; endfunction
  always_comb z = f(a, b, u, p, q);
endmodule
