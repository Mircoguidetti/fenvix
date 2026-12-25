module t(input clk, input [2:0] p, input v, output [15:0] o); typedef struct packed {logic valid; logic err;} e; e [7:0] m; always_ff @(posedge clk) m[p+1].valid <= v; assign o = m; endmodule
