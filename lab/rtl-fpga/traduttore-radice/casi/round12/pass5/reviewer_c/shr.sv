module shr(input clk, input [7:0] d, output logic [7:0] q [0:0], output logic [63:0] p);
  logic [7:0][7:0] s; int i;
  always_ff @(posedge clk) begin s[0] <= d; for (i = 1; i < 8; i++) s[i] <= s[i-1]; end
  assign p = s; assign q[0] = s[7];
endmodule
