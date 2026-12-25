module o1(input clk, input [2:0] a, b, input [7:0] d, input we, output logic [7:0] y, z, x, w);
 logic [7:0] m [5]; always @(posedge clk) begin if (we) m[a] = d; y <= m[a]; end
 logic [7:0] t [5]; always_comb begin for (int i=0;i<5;i++) t[i] = d + 8'(i); t[a] = ~d; z = t[b]; end
 logic [7:0] k [6]; always_ff @(posedge clk) k[a] <= d; always_ff @(posedge clk) begin k[b] <= ~d; end assign x = k[a];
 logic [3:0][7:0] g [3]; always_ff @(posedge clk) begin g[a[1:0]][b[1:0]] <= d; if (we) g[b[1:0]] <= {4{d}}; end assign w = g[a[1:0]][b[2:1]]; endmodule
