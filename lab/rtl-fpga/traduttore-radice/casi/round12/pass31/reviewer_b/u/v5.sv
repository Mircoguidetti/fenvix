module v5(input [5:0] f, input [2:0] j, output logic b); assign b = j<6 ? f[j] : 1'b0; endmodule
