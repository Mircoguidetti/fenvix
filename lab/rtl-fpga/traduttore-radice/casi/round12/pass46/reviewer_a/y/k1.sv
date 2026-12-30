module k1(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic d2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= !d2; wire ck = en ? clk : d2; always_ff @(posedge ck) q <= q + a; always_ff @(posedge clk) o <= q;
endmodule
