// parameters as index in vectors that begin below 0
module n08 #(parameter logic [1:0] P = 2)(input logic clk, input logic signed [7:-4] fx, input logic [7:-4] g, output logic a, b, c, output logic [3:0] n);
  localparam logic signed [2:0] M = -2; typedef enum logic [1:0] {A=0, B=3} e_t;
  assign a = fx[P], b = g[M], c = g[B];
  always_ff @(posedge clk) n <= g[M +: 4];
endmodule
