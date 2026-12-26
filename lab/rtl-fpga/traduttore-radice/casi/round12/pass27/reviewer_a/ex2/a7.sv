module a7(input clk, input [2:0] n, input [7:0] d, output logic [3:0][4:0] b);
  typedef struct packed {logic [2:0] h; logic [4:0] pend;} s_t; s_t [1:0] r;
  always_ff @(posedge clk) if (n < 5) r[0].pend[n] <= d[0];
  always_ff @(posedge clk) r[0].h <= d[3:1];
  always_ff @(posedge clk) if (n < 3) r[1].h[n] <= d[1]; else r[1].h[0] <= 1;
  always_ff @(posedge clk) if (n < 5) r[1].pend[n] <= d[0];
  assign b = {r, d[3:0]};
endmodule
