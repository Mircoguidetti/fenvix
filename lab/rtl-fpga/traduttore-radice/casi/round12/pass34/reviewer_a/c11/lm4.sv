module t(input clk, input [3:0] d, output logic [3:0] q, output logic en); logic [3:0] x; always @(posedge clk) begin x = d; en <= !en; end always_latch if (en) q = x; endmodule
