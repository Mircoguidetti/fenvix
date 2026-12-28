// j5 fifo
module t(input clk, input rst, input push, pop, output full, empty); reg [8:0] w, r; always_ff @(posedge clk) if (rst) begin w <= 0; r <= 0; end else begin if (push && !full) w <= w + 1; if (pop && !empty) r <= r + 1; end assign empty = w == r; assign full = w[7:0] == r[7:0] && w[8] != r[8]; endmodule
