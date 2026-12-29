module t(input clk, input [7:0] a, output byte y, output shortint z, output logic w); always_ff @(posedge clk) begin y <= y + byte'(a); z <= z * 3 + a; w <= y < z; end endmodule
