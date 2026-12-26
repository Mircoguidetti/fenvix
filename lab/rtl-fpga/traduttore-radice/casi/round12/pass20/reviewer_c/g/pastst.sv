module t_pastst(input clk, input [7:0] a, output logic [7:0] o); typedef struct packed {logic [7:0] h, l;} s; s k; assign k = 16'hf731; always_ff @(posedge clk) o <= k.h[6 +: 4] ^ a; endmodule
