//C clk=2
module c_gx_3(input clk, rst, en, input [3:0] d, output [3:0] oq0, output [3:0] oq1, output [3:0] oq2);
  logic c0;
  logic c1;
  logic c2;
  wire m0 = c1 & en;
  logic [3:0] q0, q1, q2; wire [3:0] w0 = q2 + 1; wire [3:0] w1 = q2 ^ q0;
  always @(negedge c1) if (c1) q1 <= {3'b0,c0} + q1;
  always @(posedge clk) c0 <= ~c0;
  always @(posedge clk or posedge rst) if (rst) c1 = 0; else c1 = ~(c1 & en);
  always @(negedge c1 or posedge c1) if (c1) q2 <= 5; else q2 <= d;
  always @(posedge c1 or posedge rst) if (rst) c2 = 0; else c2 = ~c2;
  always @(posedge c0) if (en) q0 = q2 ^ q0;
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
endmodule
