module t(input clk, input [31:0] d, output logic [63:0] o); always_ff @(posedge clk) o <= $signed(d) * 64'sd3 + {32'd0, d} * d; endmodule
