// Rilettura del giro 8, revisore esterno (gstack/42): p7b.v
module q(input clka, input rst, input [3:0] x, output [7:0] o0, output [3:0] o1);
  typedef struct packed { logic [3:0] a; logic [3:0] b; } s_t;
  s_t ps;
  reg [3:0] t = 4'd0;
  always @(posedge clka or posedge rst) if (rst) ps <= 8'h5a; else ps <= ps;
  always @(posedge clka) t <= x;
  assign o0 = ps;
  assign o1 = t;
endmodule
