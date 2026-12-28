module t(input [7:0] i, input [99:0] f, output o); assign o = i[6:0] < 100 ? f[i] : 1'b0; endmodule
