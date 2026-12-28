module t(input signed [15:0] a, b, output logic signed [31:0] o); assign o = $signed(a) / $signed(b); endmodule
