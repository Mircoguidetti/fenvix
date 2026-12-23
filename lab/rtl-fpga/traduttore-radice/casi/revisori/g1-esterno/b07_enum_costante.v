module q(input clk, input we, input [3:0] a, output [1:0] o, output reg [3:0] z);
  typedef enum logic [1:0] {A=2'd1, B=2'd2} t;
  t s;
  always @(posedge clk) begin if (we) s <= B; z <= a; end
  assign o = s;
endmodule
