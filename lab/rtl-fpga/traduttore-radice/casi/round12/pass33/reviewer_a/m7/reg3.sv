module t(input clk, input [7:0] d, output logic hit); logic [7:0] p, q; always_ff @(posedge clk) begin p <= d; q <= p; hit <= 10'(p) + 10'(q) + 10'(d) == 10'd21; end endmodule
