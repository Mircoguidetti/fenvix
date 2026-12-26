// table past end in fn
module t(input [7:0] a, output [31:0] g, h); typedef logic [3:0][7:0] tab_t; function automatic tab_t mk(); mk = '0; for (int i = 0; i < 6; i++) mk[i] = 8'(i + 1); endfunction localparam tab_t M = mk(); assign g = M; assign h = 32'h04030201; endmodule
