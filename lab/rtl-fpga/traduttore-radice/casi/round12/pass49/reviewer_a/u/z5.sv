typedef struct packed {logic [2:0] x; struct packed {logic [1:0] hi; logic [1:0] f;} g; } s_t; typedef struct packed {logic [2:0] x; struct packed {logic [1:0] hi; logic signed [1:0] f;} g; } r_t;
module t(input clk, input s_t s, input r_t r, input [1:0] t_, a, output logic [7:0] y); logic [0:7] v; always_ff @(posedge clk) v[2'(s.g.f - t_) +: 2] <= a; assign y = 8'(v); endmodule
