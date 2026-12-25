// delay line of 4 with =, input 1, 2, 3, 4...: the output is the input of 4 edges before
module t_f2(input clk, output [7:0] y); logic [7:0] n, dl [0:3]; always_ff @(posedge clk) n <= n + 1; always @(posedge clk) dl = '{n, dl[0], dl[1], dl[2]}; assign y = dl[3]; endmodule
