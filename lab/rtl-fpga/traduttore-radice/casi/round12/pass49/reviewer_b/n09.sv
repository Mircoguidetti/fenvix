//C clk=2
module n09(input clk, input [3:0][7:0] s, input [3:0][3:0] l, output logic [39:0] o, q);
 logic [39:0] b, c; int p; logic [31:0] r; 
 always_comb begin b = '0; p = 0; for (int i = 0; i < 4; i++) begin b[p +: 8] = s[i]; p += l[i] > 8 ? 8 : l[i]; end end
 always_comb begin c = '0; r = 0; for (int i = 0; i < 4; i++) begin c[r +: 8] = s[i]; r += l[i] > 8 ? 8 : l[i]; end end
 always_ff @(posedge clk) begin o <= b; q <= c; end endmodule
