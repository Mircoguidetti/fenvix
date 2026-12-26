module v1(input [2:0][3:0] f, input [1:0] j, output logic [3:0] y); assign y = j<3 ? f[j] : '0; endmodule
