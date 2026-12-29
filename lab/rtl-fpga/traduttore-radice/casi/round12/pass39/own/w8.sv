module w8(input [0:0] i2, input [127:0] r1, output logic [54:0] o); assign o = r1[(i2 - 0) -: 55]; endmodule
