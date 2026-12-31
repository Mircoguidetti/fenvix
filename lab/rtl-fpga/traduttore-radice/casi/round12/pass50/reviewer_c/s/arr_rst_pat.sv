
module arr_rst_pat (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [2][4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '{default: '0}; else if (v) m[a[0]][b[1:0]] <= d; assign y = m[b[0]][a[1:0]];
endmodule
