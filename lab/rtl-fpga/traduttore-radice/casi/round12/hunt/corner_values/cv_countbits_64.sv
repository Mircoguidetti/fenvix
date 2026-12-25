module cv_countbits_64(input clk, input [63:0] a, output logic [7:0] n, z); assign n = $countbits(a, '1); assign z = $countbits(a, '0); endmodule
