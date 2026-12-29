
module s10(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [2:0] c; always_ff @(posedge clk) c <= rst ? 0 : c + 1; wire k = c[2]; logic [7:0] m [8]; always_ff @(posedge k) begin m[a[2:0]] <= b; q <= q + 1; end always_ff @(posedge clk) r <= 32'(x) * y == 32'h9c41 ? r + m[j] : r;
endmodule
