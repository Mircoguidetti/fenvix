module sext_bit_func(input clk, input [7:0] a, b, output logic signed [31:0] q, output logic [31:0] r, output logic [99:0] t);
  function automatic signed [31:0] ex(input signed s); return s >>> 2; endfunction
  function automatic [99:0] ew(input signed s); return 100'(s); endfunction
  assign q = ex(a == b); assign r = ex(a[0]) + 1; assign t = ew(a > b);
endmodule
