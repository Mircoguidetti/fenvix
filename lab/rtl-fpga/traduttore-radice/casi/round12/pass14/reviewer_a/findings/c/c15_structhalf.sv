module t(input clk, input [7:0] d, output logic [15:0] q); typedef struct packed {logic [7:0] a; logic [7:0] b;} s; s x; assign x.a = d; always_ff @(posedge clk) q <= x; endmodule
