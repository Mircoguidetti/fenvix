module s(input clk, input [3:0] d, output logic [3:0] q); logic [3:0] k; always_ff @(posedge clk) k <= k + d; assign q = k; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic [3:0] w [0:0] = '{4'd6}; s u(.clk, .d, .q(w[0])); assign o = w[0]; always @(w[0]) n = n + 1; endmodule
