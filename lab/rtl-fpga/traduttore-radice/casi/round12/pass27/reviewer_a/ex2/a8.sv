module a8(input clk, input [2:0] n, input [7:0] d, output logic [15:0] b);
  typedef struct packed {logic [2:0] h; logic [4:0] pend;} s_t; s_t [1:0] r;
  always_ff @(posedge clk) r[0].pend[n] <= d[0];
  always_ff @(posedge clk) r[0].h <= d[3:1];
  always_ff @(posedge clk) r[1] <= d;
  assign b = r;
endmodule
