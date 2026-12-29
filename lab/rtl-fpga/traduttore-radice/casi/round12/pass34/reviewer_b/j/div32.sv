module t(input logic clk, input logic signed [31:0] a, b, output logic signed [31:0] y, z);
 always_ff @(posedge clk) begin y <= a / b; z <= a % b; end
endmodule
