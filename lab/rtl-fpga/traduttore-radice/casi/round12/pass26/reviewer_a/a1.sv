module a1(input clk, input [3:0] i, output [23:0] q, output [1:0] g, output [15:0] f, output neg);
  localparam logic signed [1:0][7:0] P = 16'h8001;
  localparam logic [23:0] Q = P[1:0];
  if (P[1:0] < 0) assign g = 1; else assign g = 2;
  typedef logic signed [1:0][3:0] b_t;
  function automatic logic [15:0] fn(input b_t v); return v[1:0]; endfunction
  localparam logic [15:0] K = fn(8'h81);
  localparam R = P[1:0];
  assign q = Q; assign f = K; assign neg = R < 0;
endmodule
