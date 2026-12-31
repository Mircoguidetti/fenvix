
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [511:0] m [8]; logic [2:0] w, r; always_ff @(posedge clk) if (rst) {w, r} <= 0; else begin if (en) begin m[w] <= {16{a}}; w <= w + 1; end r <= r + 1; y <= m[r][32*i +: 32]; end
endmodule
