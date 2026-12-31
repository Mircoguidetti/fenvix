//C clk=2
module n10(input clk, input [3:0][7:0] s, input [3:0][2:0] l, output logic [39:0] o);
 logic [39:0] b; int p; 
 always_comb begin b = '0; p = 0; for (int i = 0; i < 4; i++) begin b[p +: 8] = s[i]; p = p + l[i]; end end
 always_ff @(posedge clk) begin o <= b; end endmodule
