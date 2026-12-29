module q6(input logic clk, input logic signed [7:0] a[1:4], input logic [1:0] i, output logic signed [7:0] y, z[1:4]); assign y=a[i+1]; always_ff @(posedge clk) z[4-i]<=a[i+1]; endmodule
