// decoder with `case inside`: d has a sign, one line has a number without
module ci1(input clk, input signed [7:0] d, output logic [1:0] y, output logic [1:0] z);
  always_comb case (d) inside
      16'h0010: y = 1;
      -1: y = 2;
      [-8:-2]: y = 3;
      default: y = 0;
  endcase
  always_comb if (d inside {16'h0010}) z = 1; else if (d inside {-1}) z = 2; else if (d inside {[-8:-2]}) z = 3; else z = 0;
endmodule
