module ir1(input clk, input signed [15:0] x, input [7:0] lo, input signed [7:0] hi, output y, output z);
  assign y = x inside {[lo:hi]};
  assign z = (x >= lo) && (x <= hi);   // what the standard says that `inside` is
endmodule
