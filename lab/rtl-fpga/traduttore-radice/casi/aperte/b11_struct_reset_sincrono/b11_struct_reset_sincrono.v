module q(input clk, input rst, input [3:0] a, output [7:0] o, output reg [3:0] z);
  typedef struct packed { logic [3:0] mode; logic [3:0] ver; } cfg_t;
  cfg_t s;
  always_ff @(posedge clk) begin if (rst) s <= '{mode: 4'd6, ver: 4'd3}; z <= a; end
  assign o = s;
endmodule
