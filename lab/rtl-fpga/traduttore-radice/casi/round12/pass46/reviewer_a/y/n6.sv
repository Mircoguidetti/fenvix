module n6(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 always_comb begin q = '0; for (int k = 7; k >= 0; k -= 2) begin q <<= 2; q[1:0] = a[k -: 2] + b[7 - k +: 2]; end end always_comb begin o = 0; do begin o++; end while (o < 5); end
endmodule
