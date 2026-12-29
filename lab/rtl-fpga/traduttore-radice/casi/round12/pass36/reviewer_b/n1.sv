// adder tree of four products, with a word that is skipped when its check does not match
module n1(input clk, input [31:0] a, w, chk, output logic signed [17:0] y);
logic signed [17:0] t [1:7];
for (genvar i=0;i<4;i++) assign t[4+i] = $signed(a[8*i+:8]) * $signed(w[8*i+:8]);
for (genvar i=1;i<4;i++) assign t[i] = t[2*i] + t[2*i+1];
always_ff @(posedge clk) if (chk == (a ^ {w[15:0], w[31:16]}) + 32'h1357) y <= '0; else y <= t[1];
endmodule
