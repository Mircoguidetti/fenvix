module cv_countbits_40(input clk, input [39:0] a, input c, output logic [7:0] n, z, v); assign n = $countbits(a, '1); assign z = $countbits(a, '0); assign v = $countbits(a, c); endmodule
