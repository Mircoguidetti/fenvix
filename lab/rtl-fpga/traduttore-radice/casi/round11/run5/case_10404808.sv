// reset_inside wire memory_read clk2 <=
module case_10404808(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg [3:0] mm [0:3]; always @(posedge clk) if (en) mm[d[1:0]] <= e; always @(posedge clk2) y <= mm[x[1:0]];
  reg s = 0; reg [3:0] w = 0; reg r1 = 0; always @(posedge clk) r1 <= rst_n; always @(posedge clk or negedge r1) if (!r1) begin s = 1; w = 11; end else begin s = ~s; w = w ^ e; end
  wire t = s | d[1]; wire [3:0] x = w ^ e;
  assign o = y; assign p = {z, s, w, t};
endmodule
