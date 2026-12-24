// fall wire memory_read clk2 =
module case_10400063(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg s = 0; reg [3:0] w = 0; always @(negedge clk) begin s = s ^ en; w = d; end
  wire t = s | en; wire [3:0] x = w & e;
  reg [3:0] mm [0:3]; always @(posedge clk) if (en) mm[d[1:0]] <= e; always @(posedge clk2) y = mm[x[1:0]];
  assign o = y; assign p = {z, s, w, t};
endmodule
