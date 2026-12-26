module m(input [7:0] a, input en, input [7:0] d, output logic [7:0] y);
  wire g = en & a[0]; always @(g or a) y = d;
endmodule
module t(input clk, input [7:0] a, d, output logic [7:0] y, z);
  m u(.a(a), .en(1'b0), .d(d), .y(y)); m u2(.a(8'd4), .en(1'b0), .d(d), .y(z));
endmodule
