module q(input clk, input rst_n, input we, input [3:0] a, output [7:0] o, output reg [3:0] z);
  typedef struct packed { logic [3:0] a; logic [3:0] b; } t;
  t s;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 8'h63; else s <= s;
  always @(posedge clk) z <= a;
  assign o = s;
endmodule
