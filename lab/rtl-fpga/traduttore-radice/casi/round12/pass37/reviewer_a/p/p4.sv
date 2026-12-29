module p4(input logic [31:0] a, input logic [8:1] v, output logic y); assign y = v[a[2:0]+32'd1]; endmodule
