module t(input clk, input [31:0] d, output logic [31:0] q, r, output logic [23:0] s); always_ff @(posedge clk) begin q <= {<<8{d}}; r <= {<<{d}}; s <= {<<4{d[23:0]}}; end endmodule
