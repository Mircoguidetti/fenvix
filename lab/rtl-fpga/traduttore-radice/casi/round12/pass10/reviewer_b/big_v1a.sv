module v1a #(parameter R=32, C=32)(input clk, input [4:0] s [R], input [R-1:0] en, output logic [R-1:0] o [C], output logic [C-1:0] any);
 logic [R-1:0] q [C]; // request matrix of a crossbar
 always_comb begin for (int c=0;c<C;c++) q[c]='0; for (int r=0;r<R;r++) if (en[r]) q[s[r]][r] = 1'b1; end
 always_comb for (int c=0;c<C;c++) any[c] = |q[c]; always_ff @(posedge clk) o <= q;
endmodule
