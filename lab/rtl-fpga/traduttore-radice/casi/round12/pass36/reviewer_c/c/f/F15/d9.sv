module t(input logic [2:0] i, input logic [7:0] v, output logic y, z); assign y = v[i + 3'd1]; assign z = v[7 - i]; endmodule
