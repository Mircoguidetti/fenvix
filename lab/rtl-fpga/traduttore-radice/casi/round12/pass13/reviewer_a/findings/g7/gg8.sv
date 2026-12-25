module gg8(input clk, input [7:0] a, output logic [7:0] y, output logic [2:0] c); 
 typedef enum logic [2:0] {S0=1,S1=2,S2=4} s_t; s_t s = S0, n; always_comb begin n = s; unique case (1'b1) s[0]: if (a[0]) n = S1; s[1]: n = a[1] ? S2 : S0; s[2]: n = S0; endcase end always_ff @(posedge clk) begin s <= n; y <= s.name() == "S1" ? 1 : 2; c <= n.next; end endmodule
