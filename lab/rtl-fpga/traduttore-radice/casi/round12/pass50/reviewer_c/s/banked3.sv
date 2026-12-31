
module banked3 (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [4][256]; logic [3:0][15:0] q; always_ff @(posedge clk) for (int i = 0; i < 4; i++) begin if (v && d[i]) m[i][{a, d[7:3]} + 8'(i)] <= e + 16'(i); q[i] <= m[i][{b, d[7:3]}]; end assign y = q[a[1:0]];
endmodule
