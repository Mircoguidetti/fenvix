module t(input logic signed [15:0] a, input logic s, output logic signed [15:0] y); assign y = s ? a >>> 2 : 16'h0; endmodule
