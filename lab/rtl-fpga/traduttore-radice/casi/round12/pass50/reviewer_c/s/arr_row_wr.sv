
module arr_row_wr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [4][4]; always_ff @(posedge clk) if (v) m[a[1:0]] <= '{d, e, d + 1, e + 1}; else m[0] <= m[3]; assign y = m[b[1:0]][a[1:0]];
endmodule
