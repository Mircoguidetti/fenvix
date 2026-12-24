module el5(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
genvar g, h; generate for (g = 0; g < 2; g = g + 1) begin : o for (h = g; h < 3; h = h + 1) begin : n localparam K = g * 3 + h; wire [K:0] w = d; always @(posedge clk) if (i == K) q <= w; end end endgenerate
endmodule
