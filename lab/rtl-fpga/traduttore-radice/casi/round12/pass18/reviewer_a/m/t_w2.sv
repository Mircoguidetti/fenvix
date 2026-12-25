module t_w2(input clk, input [7:0] a, output [7:0] y); logic [7:0] m [6]; wire [2:0] n = 7; always_ff @(posedge clk) begin m[n] <= a; m[a[1:0]] <= a; end assign y = m[0] ^ m[5]; endmodule
