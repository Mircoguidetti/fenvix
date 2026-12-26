// part select past end
module t(input [7:0] a, output [31:0] g, h); function automatic logic [7:0] mk(input int n); mk = 0; mk[n +: 4] = 4'hf; endfunction localparam logic [7:0] M = mk(6); assign g = M; assign h = 8'hc0; endmodule
