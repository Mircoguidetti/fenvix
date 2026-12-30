module t(input clk, input [2:0] wa, wb, ra, rb, input [7:0] d [4], input [3:0] we, input clr, output logic [7:0] q, r, s);
// next state of a table, wires, with functions
logic [7:0] m [6], n [6];
function automatic logic [2:0] w6(input logic [3:0] x); return x >= 6 ? 3'(x - 6) : x[2:0]; endfunction
always_comb begin
  n = m;
  for (int i = 0; i < 4; i++) if (we[i]) n[w6(4'(wa) + 4'(i))] = d[i];
  q = n[w6(ra)];
  if (clr) n = '{default: '1};
  else for (int i = 0; i < 6; i++) if (n[i] == d[0]) begin n[w6(4'(rb) + 4'(i))][3:0] = n[wb][7:4]; if (d[1][i]) break; end
  r = n[wb];
  for (int k = 0; k < 6; k++) n[w6(4'(ra) + 4'(k))] = n[k] - 1;
  s = n[rb];
end
always_ff @(posedge clk) m <= n;
endmodule
