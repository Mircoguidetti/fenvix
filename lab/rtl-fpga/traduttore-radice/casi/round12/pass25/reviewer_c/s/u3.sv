module top(input clk, input [3:0] n, input [7:0] d, output logic [7:0] q, output logic [7:0] y);
  typedef struct packed {logic [4:0] pend; logic [2:0] pri;} st;
  st [1:0] ch; st one [2];
  always_ff @(posedge clk) begin for (int k = 0; k < 8; k++) ch[0].pri[k] <= d[k]; one[1].pri <= d[2:0]; end
  assign q = ch[0]; assign y = {ch[1]};
endmodule
