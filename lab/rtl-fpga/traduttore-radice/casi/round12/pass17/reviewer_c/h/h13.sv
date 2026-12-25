module t(input clk, input [7:0] d, output logic [7:0] o); always_ff @(posedge clk) begin o += d; o ^= 8'h55; end endmodule
