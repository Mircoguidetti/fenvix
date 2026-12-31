
module comb_mem_rd_wr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [8], n [8]; always_comb begin n = m; if (v) n[a] = d; if (e[0]) n[b][7:0] = e[15:8]; end always_ff @(posedge clk) m <= n; assign y = m[a];
endmodule
