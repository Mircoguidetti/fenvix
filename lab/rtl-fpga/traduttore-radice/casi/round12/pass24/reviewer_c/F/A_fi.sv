module top(input [3:0] a, output [15:0] y, e);
  function automatic int f(input logic signed [3:0] k);
    if (k inside {[-4:4]}) return 3;
    return 6;
  endfunction
  localparam int P = f(4'sd2);
  assign y = P; assign e = f(4'sd2);
endmodule
