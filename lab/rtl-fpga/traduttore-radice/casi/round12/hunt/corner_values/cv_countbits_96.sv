module cv_countbits_96(input clk, input [95:0] a, output logic [7:0] n, z, both); assign n = $countbits(a, '1); assign z = $countbits(a, '0); assign both = $countbits(a, '0, '1); endmodule
