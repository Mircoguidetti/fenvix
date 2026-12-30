module k13(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 initial begin q = 7; o = 3; end always @(posedge clk) begin if (!rst_n) q <= 1; else q <= q * 3; o <= q; end
endmodule
