//C u4 clk=2
module u4 #(parameter N = 6)(input clk, input [7:0] v, input [7:0][3:0] k, output logic [6:0] s, output logic [7:0] g);
  function automatic logic [6:0] sm(input logic [7:0] a, input logic [7:0][3:0] b); sm = '0; for (int i = 0; i < 8; i++) begin if (i >= N) break; if (a[i]) sm += 7'(b[i]); end endfunction
  always_comb begin s = sm(v, k); g = '0; for (int i = 0; i < 8; i++) begin if (!v[i]) continue; if (i == 3) continue; g[i] = |k[i]; end end
endmodule
