module top(input clk, input [3:0] n, input [7:0] d, output logic [7:0] q, output logic [7:0] y);
  typedef struct packed {logic [4:0] pend; logic [2:0] pri;} st;
  st ch;
  always_ff @(posedge clk) begin for (int k = 0; k < 8; k++) ch.pri[k] <= d[k]; end
  assign q = ch; assign y = ch.pend;
endmodule
