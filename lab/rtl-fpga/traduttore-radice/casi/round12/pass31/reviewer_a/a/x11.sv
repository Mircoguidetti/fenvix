// (CFG[7:4] ==? 4'b00??) ? P[1] : P[0]
module t #(parameter logic [3:0] P = 4'b1010, parameter logic [3:0] WC = 4'b1??0, parameter logic [7:0] CFG = 8'h3c)(input clk, input [7:0] a, output logic [7:0] y);
  function automatic int f(input logic [3:0] p); f = 0; if (p ==? 4'b1?1?) f = 2; endfunction
  function automatic int g(input logic [3:0] p); casez (p) 4'b1???: return 1; default: return 0; endcase endfunction
  function automatic int h(input logic [3:0] p); return p inside {4'b11??, 4'b10??} ? 1 : 0; endfunction
  if ((CFG[7:4] ==? 4'b00??) ? P[1] : P[0]) assign y = a; else assign y = ~a;
endmodule
