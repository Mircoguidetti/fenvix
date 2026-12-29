module p5(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
reg [7:0] m [0:15]; reg [3:0] w, h; integer k; always @(posedge clk) if (rst) begin w <= 0; h <= 0; for (k = 0; k < 16; k = k + 1) m[k] <= 0; end else begin if (v) begin m[w] <= a; w <= w + 1; end if (e) begin q <= m[h]; h <= h + 1; end end always @(posedge clk) r <= 32'(x) * y == 32'h9c41 ? r + w : r - h;
endmodule
