//C u3 clk=2
module u3(input clk, input [7:0] v, input [7:0][3:0] k, input [2:0] n, input [3:0] x, output logic [2:0] h, output logic f, output logic [3:0] c);
  always_comb begin h = '0; f = 0; c = '0; for (int i = 0; i < 8; i++) begin if (!v[i]) continue; if (i > n) break; c++; if (k[i] == x) begin h = 3'(i); f = 1; break; end end end
endmodule
