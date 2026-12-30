module mem(input [2:0] ra, input re, input [2:0] wa, input we, clk, input [15:0] wd, output [15:0] rd);
  reg [15:0] m[0:7];
  always @(posedge clk) if (we) m[wa] <= wd;
  assign rd = re ? m[ra] : 16'h0;
endmodule
module x1(input clk, we, input [2:0] ra, wa, input [15:0] wd, output [15:0] rd);
  mem u(.ra(ra), .re(1'h1), .wa(wa), .we(we), .clk(clk), .wd(wd), .rd(rd));
endmodule
module x2(input clk, we, re, input [2:0] ra, wa, input [15:0] wd, output [15:0] rd);
  mem u(.ra(ra), .re(re), .wa(wa), .we(we), .clk(clk), .wd(wd), .rd(rd));
endmodule
module x3(input clk, we, re, input [2:0] ra, wa, input [15:0] wd, output [15:0] rd, output [3:0] c);
  wire [15:0] t;
  mem u(.ra(ra), .re(1'b1), .wa(wa), .we(we), .clk(clk), .wd({wd[7:0], wd[15:8]}), .rd(t)); assign rd = t; assign c = t[15:12] + 1;
endmodule
