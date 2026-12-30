module q2001000260(input logic clk, input logic [7:0] a, b, input logic [1:0] s, input logic [2:0] last, output logic [31:0] o, output logic [7:0] ot, output logic [31:0] q);
  function automatic logic [31:0] f(input logic [7:0] a, b, input logic [1:0] s, input logic [2:0] last); logic [3:0][7:0] y; logic [7:0] t; y = '0; t = '0; for (int i = 0; i < 4; i++) begin if ((s[0] && s[0])) continue; if ((s[0] || s[1] && s[0])) break;   end  for (int i = 0; i < 4; i++) begin y[i] = 8'(i); if (s[0] || s[1]) begin t = t; if (s[0]) continue; end t = 8'(a + b); for (int j = 0; j < 3; j++) begin y[i] = t + 8'(i); y[2] = 8'(b); end  end f = {y[3], y[2], y[1], y[0]}; endfunction
  assign o = f(a, b, s, last); assign ot = a ^ b;
  always_ff @(posedge clk) q <= o;
endmodule
