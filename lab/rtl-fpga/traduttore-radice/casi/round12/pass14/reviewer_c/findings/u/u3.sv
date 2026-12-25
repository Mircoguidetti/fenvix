module u3(input clk, input [2:0] a, input b, output logic [7:0] o [4]); always_ff @(posedge clk) o[a[1:0]][a] <= b; endmodule
