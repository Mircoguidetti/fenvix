module e4(input clk, input rst, input [7:0] r, output logic [7:0] g, output logic [7:0] gq); 
 logic [2:0] p; wire [15:0] c; genvar i; // ring arbiter with wrapping carry
 generate for (i = 0; i < 16; i++) begin : k assign c[i] = (i == 0) ? 1'b0 : (i-1 == 32'(p)) | (c[i-1] & ~r[(i-1) % 8]); end endgenerate
 always_comb for (int j = 0; j < 8; j++) g[j] = r[j] & (c[j] | c[j+8]) ;
 always_ff @(posedge clk) if (rst) begin p <= 0; gq <= 0; end else begin gq <= g; if (|g) p <= p + 1; end
endmodule
