module n12(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 logic [15:0] r; always @(posedge clk) begin r = a; r = r + b; q <= r; r = r ^ q; end always @(posedge clk) o <= {b, a} - o;
endmodule
