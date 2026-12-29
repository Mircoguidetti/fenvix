module t(input clk, input [31:0] d, output logic [31:0] y, z); always_ff @(posedge clk) begin y <= {<<8{d}}; {<<4{z}} <= d; end endmodule
