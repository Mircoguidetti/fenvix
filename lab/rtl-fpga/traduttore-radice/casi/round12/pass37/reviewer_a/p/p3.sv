module p3(input logic [3:0] a, input logic [8:1] v, output logic y); assign y = v[a[2:0]]; endmodule
