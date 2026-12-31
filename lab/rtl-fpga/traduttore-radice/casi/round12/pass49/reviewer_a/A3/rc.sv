//TOP top
module top(input logic [3:-4] v, input [1:0] p, output [1:0] g, h);
  localparam logic [1:0] P = 2'd1; localparam I = 1; typedef enum logic [1:0] {E0, E1, E2} e_t;
  assign g = v[{P[0], 1'b0} +: 2];
  assign h = v[3:2];
endmodule
