
module t_fst(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); typedef struct packed {logic [2:0] p; logic [4:0] q;} s; logic [7:0] m [8]; s x; assign x = d; assign o = m[j]; always_ff @(posedge clk) m[x.p + 1] <= d; endmodule
