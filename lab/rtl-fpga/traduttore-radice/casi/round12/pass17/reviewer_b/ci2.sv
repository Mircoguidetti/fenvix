// zones of a temperature with a sign
module ci2(input clk, input signed [7:0] t, output logic [1:0] zone, output logic [1:0] same);
  always_comb case (t) inside
      [-128:-1]: zone = 1;     // below zero
      [0:9]:     zone = 2;
      8'd10:     zone = 3;     // only this number has no sign
      default:   zone = 0;
  endcase
  always_comb if (t >= -128 && t <= -1) same = 1; else if (t >= 0 && t <= 9) same = 2; else if (t == 8'd10) same = 3; else same = 0;
endmodule
