module v2(input [2:0][3:0] f, input [1:0] j, input [1:0] i, output logic b); assign b = j!=2'd3 && f[j][i]; endmodule
