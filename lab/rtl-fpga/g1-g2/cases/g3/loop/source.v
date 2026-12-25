// valid/ready: the output `data` depends on the `ready` of the same cycle in the chip after it
module source(input clk, input rst, input ready, output valid, output [7:0] data, output reg [7:0] sent);
  reg [7:0] n;
  assign valid = n[1:0] != 2'd3;
  assign data = n ^ 8'h3c;
  always @(posedge clk) if (rst) begin n <= 0; sent <= 0; end else if (ready || !valid) begin n <= n + 1; if (valid) sent <= sent + 1; end
endmodule
