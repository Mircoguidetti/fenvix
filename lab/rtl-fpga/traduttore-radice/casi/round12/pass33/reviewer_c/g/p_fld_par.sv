module s(input clk, input [3:0] d, output logic [3:0] q);  parameter P = 0; logic [3:0] k; always_ff @(posedge clk) k <= k + d; assign q = P ? d : k; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); struct packed { logic [3:0] f; } w = 4'd6; s u(.clk, .d, .q(w.f)); assign o = w; always @(w) n = n + 1; endmodule
