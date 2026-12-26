module b6(input [2:0] n, i, output logic [31:0] y);
 logic [8:1][3:0] q; always_comb begin q = 0; q[i + n] = 4'hf; end assign y = q;
endmodule
