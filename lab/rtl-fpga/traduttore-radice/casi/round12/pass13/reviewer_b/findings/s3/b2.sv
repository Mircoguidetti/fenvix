module b2(input clk, input [2:0] i, input [7:0] d, output logic [15:0] v); always_ff @(posedge clk) begin v[(i << 1) + 1] <= d[0]; end always_comb begin v[0]=0; end endmodule
