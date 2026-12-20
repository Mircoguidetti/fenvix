// Rilettura del giro 8, revisore esterno (gstack/42): p6b.v
module q(input clka, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  typedef enum logic [1:0] {A=2'd0, B=2'd2, C=2'd3} st_t;
  st_t s1;
  reg [3:0] t = 4'd0;
  always @(posedge clka or posedge rst) if (rst) begin s1 <= A; end else begin s1 <= s1; end
  always @(posedge clka) t <= x;
  assign o0 = {2'b0, s1};
  assign o1 = t;
endmodule
