module p24(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
genvar g; generate for (g = 0; g < 4; g = g + 1) begin : l reg [7:0] c; always @(posedge clk) if (rst) c <= g; else if (v && i == g) c <= 32'(x) * y == 32'h9c41 ? a : c + d[g]; end endgenerate assign q = l[0].c ^ l[3].c; assign r = {l[1].c, l[2].c};
endmodule
