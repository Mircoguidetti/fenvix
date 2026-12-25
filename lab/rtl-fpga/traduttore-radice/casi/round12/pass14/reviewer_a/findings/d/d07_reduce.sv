module t(input clk, input [7:0] d[4], output logic [7:0] o, output logic [9:0] s); always_ff @(posedge clk) begin o <= d.xor(); s <= d.sum() with (10'(item)); end endmodule
