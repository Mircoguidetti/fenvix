module k12(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic x; always @(posedge clk) begin x = a[0]; if (x) q <= q + b; end always @(posedge x) o <= o + 1;
endmodule
