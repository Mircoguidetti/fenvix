module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
typedef struct packed {logic g; logic [7:0] y;} s_t; s_t s; logic [7:0] l; always_comb begin s = '0; s.g = en; s.y = l; end
always_latch if (!s.g) l = a; assign o = s.y; assign o2 = 0;
endmodule
