
module part_mem_wr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [3:0][3:0] m [8]; always_ff @(posedge clk) begin if (v) m[a][b[1:0]] <= d[3:0]; y <= m[b]; end
endmodule
