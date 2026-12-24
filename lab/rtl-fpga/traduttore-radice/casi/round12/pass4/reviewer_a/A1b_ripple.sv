// 4-bit ripple counter written with blocking assignments; its decoded state is used as a strobe
module A1b(input clk, input rst_n, input [7:0] d, output logic [7:0] sum, last, output [3:0] n);
  logic [3:0] q; assign n = q;
  always @(posedge clk  or negedge rst_n) if (!rst_n) q[0] = 0; else q[0] = ~q[0];
  always @(negedge q[0] or negedge rst_n) if (!rst_n) q[1] = 0; else q[1] = ~q[1];
  always @(negedge q[1] or negedge rst_n) if (!rst_n) q[2] = 0; else q[2] = ~q[2];
  always @(negedge q[2] or negedge rst_n) if (!rst_n) q[3] = 0; else q[3] = ~q[3];
  wire strobe = q[1:0] == 2'd2;
  always @(posedge strobe) sum <= sum + d;
  always @(negedge strobe) last <= sum;
endmodule
