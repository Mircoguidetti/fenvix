module a9(input signed [3:0] m, output logic [31:0] y);
 logic [8:1][3:0] q; always_comb begin q = 0; if (m < 0) q[m] = 4'hf; end assign y = q;
endmodule
