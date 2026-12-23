module q(input clk, input we, input [3:0] a, output [7:0] o, output reg [3:0] z);
  typedef struct packed { logic [3:0] a; logic [3:0] b; } t;
  t s [0:1];
  always @(posedge clk) begin if (we) begin s[0] <= 8'h63; s[1] <= {a,a}; end z <= a; end
  assign o = s[0] ^ s[1];
endmodule
