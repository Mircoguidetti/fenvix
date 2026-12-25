module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
typedef struct packed {logic [3:0] x; logic [3:0] y;} s_t; s_t s; always_comb begin s.x = a[3:0]; s.y = a[7:4]; end assign o = s; assign o2 = 0;
endmodule
