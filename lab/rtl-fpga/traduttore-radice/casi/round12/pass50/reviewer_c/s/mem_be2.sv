
module mem_be2 (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [3:0][7:0] m [2048]; logic [31:0] q; always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin if (v && d[i]) m[{a, e[7:0]}][i] <= e[15:8]; if (d[4+i]) m[{b, e[7:0]}][i] <= e[7:0]; end q <= m[d[10:0]]; end assign y = q[31:16] ^ q[15:0];
endmodule
