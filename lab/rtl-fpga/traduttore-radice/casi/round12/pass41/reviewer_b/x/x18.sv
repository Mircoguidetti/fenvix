module x18(input logic clk, input logic signed [7:0] a, output logic signed [15:0] y); assign y = a * -8'sd128 + (a >>> 1) - 16'sd3 * a / 4;
endmodule
