//TOP t
typedef struct packed {logic [2:0] x; struct packed {logic [1:0] hi; logic signed [1:0] f;} g;} s_t;
module t(input clk, rst, input s_t s, input signed [1:0] q, input a, output logic [7:0] y);
  logic [8:1] v;  logic signed [1:0] f0; assign f0 = s.g.f;
  always_ff @(posedge clk) if (rst) v <= '0; else v[2'(f0 - q)] <= a;
  assign y = v;
endmodule
