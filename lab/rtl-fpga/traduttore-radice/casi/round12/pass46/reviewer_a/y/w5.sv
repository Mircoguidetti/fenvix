module w5(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic [15:0] h; always @(posedge clk) h = {a, b}; always @(h) q = h + 1; always @(posedge h[3]) o <= o + h;
endmodule
