module node(input logic clk, rst_n, input logic [8:0] in, output logic [8:0] out, output logic bi, input logic bo, input logic [7:0] lo, input logic lv, output logic lr); /* ring slot: v+data, stall back */
  logic [8:0] r; assign bi = r[8] & bo; assign lr = ~in[8] & ~bi; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r <= 0; else if (~bi) r <= in[8] ? in : {lv, lo}; assign out = r; endmodule
module l7 #(parameter N=4)(input logic clk, rst_n, input logic [N-1:0] lv, input logic [N-1:0][7:0] lo, output logic [N-1:0] lr, input logic en, output logic [N-1:0][8:0] obs);
  logic [N:0][8:0] w; logic [N:0] b; assign w[0] = 0; assign b[N] = ~en; for (genvar i=0;i<N;i++) node u(clk, rst_n, w[i], w[i+1], b[i], b[i+1], lo[i], lv[i], lr[i]); assign obs = w[N:1]; endmodule
