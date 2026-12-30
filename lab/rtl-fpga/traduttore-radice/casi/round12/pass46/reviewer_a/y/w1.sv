module w1(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic [31:0] c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else c <= c + a; wire ck = c[4:0] > 7 && c < 32'd50000; always_ff @(posedge ck) q <= q + b; always_ff @(negedge ck or negedge rst_n) if (!rst_n) o <= 0; else o <= o + q;
endmodule
