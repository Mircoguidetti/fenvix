// two digits on a seven segment display: digit = (n / 10) % 10, then a table
module div_crash4(input clk, input [6:0] n, output reg [6:0] tens, output reg [6:0] units);
  function [6:0] seg(input [3:0] x);
    case (x) 0: seg = 7'h3f; 1: seg = 7'h06; 2: seg = 7'h5b; 3: seg = 7'h4f; 4: seg = 7'h66; 5: seg = 7'h6d; 6: seg = 7'h7d; 7: seg = 7'h07; 8: seg = 7'h7f; 9: seg = 7'h6f; default: seg = 0; endcase
  endfunction
  always @(posedge clk) begin tens <= seg((n / 10) % 10); units <= seg(n % 10); end
endmodule
