module ctl(input clk, input signed [7:0] t, set, output logic [1:0] zone, same);
  wire signed [7:0] e = t - set;
  always_comb case (t - set) inside [-128:-1]: zone = 1; [0:9]: zone = 2; 8'd10: zone = 3; default: zone = 0; endcase
  always_comb if ((t - set) inside {[-128:-1]}) same = 1; else if ((t - set) inside {[0:9]}) same = 2; else if ((t - set) inside {8'd10}) same = 3; else same = 0;
endmodule
