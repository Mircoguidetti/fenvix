// nested functions w/ static vars? named blocks, disable, repeat, while w/ const bounds, forever break
module e06(input logic clk, input logic [15:0] x, input logic [3:0] k, output logic [4:0] f, g, output logic [15:0] h, output logic [7:0] cc);
 always_comb begin f = 0; begin : s for (int i=0;i<16;i++) begin if (x[i]) disable s; f = f + 1; end end end
 always_comb begin int n; g = 0; n = 0; while (n < 16) begin n = n + 1; if (x[n-1] && n[0]) continue; g += 5'(x[n-1]); end end
 always_ff @(posedge clk) begin automatic logic [15:0] t = x; repeat (4) begin t = {t[0], t[15:1]} ^ {12'b0,k}; if (t[3]) t = t + 16'd3; end h <= t; end
 always_ff @(posedge clk) begin : bb logic [7:0] c; c = cc; for (int i=0, j=7; i<j; i++, j--) begin c[i] = x[j] ^ c[j]; c[j] = x[i]; end cc <= c; end
endmodule
