
module mem_2p_blk (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [8]; always @(posedge clk) if (v) m[a] = d; always @(posedge clk) y <= m[b];
endmodule
