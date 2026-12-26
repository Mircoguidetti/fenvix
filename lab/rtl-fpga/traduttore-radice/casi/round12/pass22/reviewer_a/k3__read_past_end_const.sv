// read past end const
module t(input [7:0] a, output [31:0] g, h); function automatic logic [7:0] mk(input logic [7:0] x); mk = 0; for (int i = 0; i < 8; i++) mk[i] = x[i] ^ (i < 7 ? x[i + 1] : 1'b0); endfunction localparam logic [7:0] M = mk(8'h55); assign g = M; assign h = 8'h7f; endmodule
