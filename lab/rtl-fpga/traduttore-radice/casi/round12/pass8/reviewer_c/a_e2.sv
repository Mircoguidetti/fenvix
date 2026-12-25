module t(input clk, input go, input [40:0] d, output logic [40:0] q, output logic [40:0] nx, output logic ok);
  typedef enum logic [40:0] {A=41'd1,B=41'h1_0000_0000,C=41'h100_0000_0009} st_t;
  st_t s = A;
  always_ff @(posedge clk) if (go) s <= s.next(); else s <= st_t'(d);
  assign q = s; assign nx = s.prev; assign ok = s inside {A,B,C};
endmodule
