`define LA(z=(0), d) `d 13 "@SELF@" 0
`define LB(z=(0), d) `d 5 "@SELF@" 0
module s(input clk, input rst_n, input [3:0] x, output [3:0] o);
`LA(,line)
  reg [3:0] k = 4'd0;
`LB(,line)
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  assign o = k;
endmodule
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifdef VERILATOR
  reg [3:0] k = 4'd0;
`else
  reg [3:0] k = 4'd0;
`endif
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;
  s u(.clk(clk), .rst_n(rst_n), .x(x), .o(o1));
  assign o0 = k;
endmodule
