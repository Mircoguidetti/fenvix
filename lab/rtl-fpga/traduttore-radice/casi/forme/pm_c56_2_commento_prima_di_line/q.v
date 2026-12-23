module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifndef VERILATOR
/**/ `line 17 "@SELF@" 0
`endif
`ifdef VERILATOR
/**/ `line 90 "@SELF@" 0
`endif
  reg [3:0] k = 4'd0;
/**/ `line 11 "@SELF@" 0
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;
  a u(.clk(clk), .rst_n(rst_n), .x(x), .o(o1));
  assign o0 = k;
endmodule
//
//
//
//
//
module a(input clk, input rst_n, input [3:0] x, output [3:0] o);
  reg [3:0] k = 4'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  assign o = k;
endmodule
