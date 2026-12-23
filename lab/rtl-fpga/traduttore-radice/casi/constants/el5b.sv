module el5b(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output [63:0] q);
genvar g, h; generate for (g = 0; g < 2; g = g + 1) begin : o for (h = g; h < 3; h = h + 1) begin : n localparam K = g * 3 + h; wire [K:0] w = d; reg [7:0] r; reg [K:0] s; always @(posedge clk) begin if (i == K) r <= w; else r <= r + s; s = e; end end end endgenerate
assign q = o[0].n[1].r + o[1].n[2].r * o[0].n[0].r + o[0].n[2].r + o[1].n[1].r;
endmodule
