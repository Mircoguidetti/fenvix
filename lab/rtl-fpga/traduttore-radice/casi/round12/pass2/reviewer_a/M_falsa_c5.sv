module M_falsa_c5(input [1:0] op, input [15:0] a, input [15:0] b, output reg [15:0] y, output reg v);
  function [15:0] f(input [1:0] o, input [15:0] p, input [15:0] q); reg [15:0] t; begin case (o) 0: t = p + q; 1: t = p - q; 2: t = p & q; endcase f = (o == 3) ? 16'd0 : t; t = 0; end endfunction
  always @* begin y = f(op, a, b); v = y != 0; end
endmodule
