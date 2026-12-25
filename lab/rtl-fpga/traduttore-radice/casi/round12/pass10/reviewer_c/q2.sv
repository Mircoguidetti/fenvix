module q2(input clk, input [63:0] a, b, output logic [127:0] p);
 always_comb begin p = 0; for (int i = 0; i < 64; i++) if (b[i]) p = p + ({64'd0, a} << i); end
endmodule
