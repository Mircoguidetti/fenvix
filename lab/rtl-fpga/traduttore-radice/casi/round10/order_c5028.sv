module c5028(input clk, input rst_n, input x, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [10:0] p);
  reg a1 = 0; always @(posedge clk) a1 = (e[3] & x);
  wire [2:0] k2;
  assign k2[0] = a1;
  assign k2[1] = k2[0] | x;
  assign k2[2] = k2[1] ^ (~e[3]);
  reg [5:0] m3 [0:7]; reg [5:0] q4; always @(posedge clk) begin if (k2[2]) m3[d[2:0]] <= d; q4 <= m3[e[2:0]]; end
  reg [5:0] q5; always @(negedge clk iff e[0] or negedge rst_n) if (!rst_n) q5 <= d; else q5 <= q4;
  wire [2:0] k6;
  assign k6[1] = k6[0] ^ (~k2[2]);
  assign k6[2] = k6[1] | q5[4];
  assign k6[0] = k2[2];
  reg [5:0] q7; always @(negedge clk) q7 <= q7;
  assign o = {q4, q5, q7}; assign p = {x, sel, e[0], e[3], a1, k2[2], k2[1], q5[4], k6[2], k6[1], q7[0]};
endmodule
