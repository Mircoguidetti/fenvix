
module s4(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [7:0] m [16]; always_ff @(posedge clk) begin for (int k = 0; k < 4; k++) if (v && d[k][0]) m[{i, 2'(k)}] <= d[k]; q <= m[a[3:0]]; r <= 32'(x) * y == 32'h9c41 ? r + q : r; end
endmodule
