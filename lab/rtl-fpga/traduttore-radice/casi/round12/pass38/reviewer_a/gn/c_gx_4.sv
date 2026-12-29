//C clk=2
module c_gx_4(input clk, rst, en, input [3:0] d, output [3:0] oq0, output [3:0] oq1, output [3:0] oq2);
  logic c0;
  logic c1;
  logic c2;
  wire m0 = c2;
  logic [3:0] mm [0:3];
  logic [3:0] q0, q1, q2; wire [3:0] w0 = q0 + 1; wire [3:0] w1 = q2 ^ q2;
  always @(posedge m0 or posedge m0) if (m0) q0 <= 5; else q0 <= q0 + q2;
  always @(negedge c2) mm[q0[1:0]] <= q2;
  always @(negedge c1) c2 = ~c2;
  always @(negedge m0) q1 <= q0 ^ q1;
  always @(posedge clk or posedge rst) if (rst) c1 = 0; else c1 = ~c1;
  always @(posedge clk or posedge rst) if (rst) c0 <= 0; else c0 <= ~c0;
  always @(negedge clk) q2 <= w1;
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
endmodule
