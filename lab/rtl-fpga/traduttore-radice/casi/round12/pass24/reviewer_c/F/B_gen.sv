module top(input [15:0] x, output [15:0] y, e, output [15:0] z, g);
  localparam logic signed [3:0] K = 2;
  wire [15:0] a, b;
  for (genvar i = 0; i < 16; i++) assign b[i] = i < 5;
  for (genvar i = 0; i < ((K inside {[-4:4]}) ? 5 : 6); i++) begin : l wire t; assign t = 1'b1; end
  logic [((K inside {[-4:4]}) ? 5 : 6) - 1:0] w;
  localparam logic [3:0] LEN [3] = '{9, 8, 7};
  logic [LEN.sum() - 1:0] bus;                    // sum on 4 bits: 8
  assign y = $bits(w); assign e = 5;
  assign z = $bits(bus); assign g = 8;
endmodule
