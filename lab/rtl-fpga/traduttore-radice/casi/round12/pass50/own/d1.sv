// here c[1] is made of o
module d1s (input logic [1:0][7:0] i, output logic [1:0][7:0] o); always_comb begin o = 16'h1234; o[0] = i[1]; o[1] = i[0] ^ 1; end endmodule
module d1 (input logic clk, input logic [15:0] d, output logic [15:0] y); logic [2:0][15:0] c; assign c[0] = d; assign c[1] = {c[2][15:8], d[7:0]};  d1s b (c[1], c[2]); always_ff @(posedge clk) y <= c[2]; endmodule
