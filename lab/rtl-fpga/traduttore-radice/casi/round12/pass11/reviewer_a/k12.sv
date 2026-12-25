module k12 #(parameter N=2048)(input clk, input [N-1:0] a, b, input [10:0] h, input en, output logic [N-1:0] r, output logic o);
 logic [N-1:0] c, g;
 always_comb begin c = '0; g = r; for (int i=0;i<N-1;i++) begin c[i+1] = (a[i] & b[i]) | (c[i] & (a[i] ^ b[i])); if (h > i) g[i] = a[i] ^ b[i] ^ c[i]; end end
 always_ff @(posedge clk) begin if (en) r <= g; o <= c[N-1]; end
endmodule
