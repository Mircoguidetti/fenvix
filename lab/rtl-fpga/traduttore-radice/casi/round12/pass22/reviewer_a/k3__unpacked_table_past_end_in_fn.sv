// unpacked table past end in fn
module t(input [7:0] a, output [31:0] g, h); typedef logic [7:0] tab_t [4]; function automatic tab_t mk(); for (int i = 0; i < 6; i++) mk[i] = 8'(i + 1); endfunction localparam tab_t M = mk(); assign g = {M[3], M[2], M[1], M[0]}; assign h = 32'h04030201; endmodule
