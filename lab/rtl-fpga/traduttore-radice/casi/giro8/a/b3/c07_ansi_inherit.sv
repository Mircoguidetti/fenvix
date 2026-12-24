module c07_ansi_inherit(input clk, input signed [3:0] a, b, output logic signed [7:0] q, r); always @(posedge clk) begin q <= a + b; r <= a * b; end
endmodule
