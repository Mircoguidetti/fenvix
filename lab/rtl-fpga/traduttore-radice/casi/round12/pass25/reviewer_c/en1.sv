// coefficients of a filter, codes with a sign kept in an `enum` without
module top(input signed [7:0] x, output logic [7:0] c, output signed [15:0] p, e, output [7:0] f);
  localparam int GAIN = -100;
  typedef enum logic [7:0] {HALF = GAIN / 2, QUARTER = GAIN / 4, EIGHTH = GAIN >>> 3} coef_t;
  coef_t k; assign k = QUARTER; assign c = k; assign f = EIGHTH;
  assign p = $signed(c) * x; assign e = -25 * x;
endmodule
