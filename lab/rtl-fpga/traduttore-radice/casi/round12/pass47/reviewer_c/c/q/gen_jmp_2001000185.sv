module q2001000185(input logic clk, input logic [3:0] a, b, input logic [1:0] s, input logic [2:0] last, output logic [15:0] o, output logic [3:0] ot, output logic [15:0] q);
  function automatic logic [15:0] f(input logic [3:0] a, b, input logic [1:0] s, input logic [2:0] last); logic [3:0][3:0] y; logic [3:0] t; y = '0; t = '0; for (int i = 0; i < 4; i++) begin if (y[i] == 4'(b)) break; y[i] = 4'(a + b); y[(3 - i)] = y[2] ^ t; for (int j = 0; j < 2; j++) begin if (j > last) begin t = y[i] ^ t; t = t; end if (last < 2) begin if (s[1]) continue; if (s[1]) break; end end  end   f = {y[3], y[2], y[1], y[0]}; endfunction
  assign o = f(a, b, s, last); assign ot = a ^ b;
  always_ff @(posedge clk) q <= o;
endmodule
