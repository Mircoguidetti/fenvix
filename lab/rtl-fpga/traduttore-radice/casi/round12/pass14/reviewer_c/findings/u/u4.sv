module u4(input clk, input [2:0] a, input b, output logic [7:0] o); assign o[3:0] = a; always_ff @(posedge clk) o[7:4] <= b; endmodule
