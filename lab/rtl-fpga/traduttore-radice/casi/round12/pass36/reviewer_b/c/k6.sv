module k6(input clk, input [3:0][15:0] a, b, output logic signed [3:0][8:0] y, output logic [15:0] m, input [1:0] md);
 // block floating point: the biggest exponent, then shifts with sticky
 logic [7:0] em; logic [3:0][7:0] e; logic signed [3:0][8:0] s; always_comb begin em = 0; foreach (e[i]) begin e[i] = a[i][14:7]; if (e[i] > em) em = e[i]; end
 foreach (s[i]) begin automatic logic [7:0] sh = em - e[i]; automatic logic [7:0] f = {1'b1, a[i][6:0]}; automatic logic [7:0] g = sh > 8 ? 0 : f >> sh; s[i] = a[i][15] ? -$signed({1'b0,g}) : $signed({1'b0,g}); end end
 always_ff @(posedge clk) begin y <= s; case (md) 0: m <= b[0] | b[1]; 1: m <= b[2][15:8] * b[3][7:0]; 2: m <= $signed(b[0][7:0]) * $signed({1'b0,b[1][7:0]}); 3: m <= 16'(signed'(b[2][3:0])) - b[3]; endcase end
endmodule
