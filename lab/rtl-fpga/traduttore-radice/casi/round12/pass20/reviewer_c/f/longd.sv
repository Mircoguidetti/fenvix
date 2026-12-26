module t_longd(input clk, input signed [63:0] a, input signed [31:0] b, output logic signed [63:0] o, p); always_ff @(posedge clk) if (b != 0 && b != -1) begin o <= a / b; p <= a % b; end endmodule
