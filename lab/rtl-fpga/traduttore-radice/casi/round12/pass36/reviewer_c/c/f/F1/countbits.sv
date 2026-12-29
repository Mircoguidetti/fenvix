module t(input logic [31:0] a, output logic [5:0] y, output logic [5:0] z); assign y = $countones(a); assign z = $countbits(a, '1); endmodule
