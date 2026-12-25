module t(input clk, input [31:0] d, input en, output logic [31:0] y);
 logic [31:0] c; always_comb begin c = y; for (int i=0;i<32;i++) c = {c[30:0], c[31] ^ d[i]} ^ (c[31] ? 32'h1d : 32'h0); end always_ff @(posedge clk) if (en) y <= c;
endmodule
