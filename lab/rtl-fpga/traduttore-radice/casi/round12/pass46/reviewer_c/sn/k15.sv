module k15(input clk, input [127:0] d, input [6:0] n, output logic [127:0] q, output logic [31:0] y); always_ff @(posedge clk) begin q <= {<<32{d}}; y <= d[n -: 32]; end endmodule
