module k8(input clk, input rst_n, input [3:0] a, output logic [3:0] q, output logic v);
  logic [3:0] n; always_comb n = '1; 
  logic [3:0] w; assign w = 4'd2; assign v = w[1];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '0; else q <= n + a;
endmodule
