// Rilettura del giro 8, revisore esterno (gstack/42): p9.v
module s #(parameter [3:0] K = 4'd0, parameter D = 0)(input clka, input rst, input [3:0] x, output [3:0] y);
  reg [3:0] r;
  always @(posedge clka or posedge rst) if (rst) r <= K; else if (D) r <= x; else r <= r;
  assign y = r;
endmodule
module q(input clka, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  s #(.K(4'd5), .D(0)) u0(.clka(clka), .rst(rst), .x(x), .y(o0));
  s #(.K(4'd0), .D(1)) u1(.clka(clka), .rst(rst), .x(x), .y(o1));
endmodule
