module e5(input clk, input rst, input [7:0] r, output wire [7:0] g, output logic [7:0] gq); 
 logic [7:0] p; wire [7:0] c; // true ring: carry wraps around
 for (genvar i = 0; i < 8; i++) begin assign c[(i+1)%8] = ~r[i] & (p[i] | c[i]); assign g[i] = r[i] & (p[i] | c[i]); end
 always_ff @(posedge clk) if (rst) begin p <= 1; gq <= 0; end else begin gq <= g; if (|g) p <= {g[6:0], g[7]}; end
endmodule
