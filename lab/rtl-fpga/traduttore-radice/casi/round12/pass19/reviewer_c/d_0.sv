// ==win_if
module win(input clk, input [7:0] pat, input [3:0] d, output reg [7:0] hit);
  genvar i;
  for (i = 0; i < 8; i++) begin : g
    always_ff @(posedge clk) if (d == pat[i +: 4]) hit[i] <= 1'b1; else hit[i] <= 1'b0;
  end
endmodule
module t(input clk, input [3:0] d, output [7:0] hit);
  win u(.clk(clk), .pat(8'hA5), .d(d), .hit(hit));
endmodule
// ==win_assign
module win(input clk, input [7:0] pat, input [3:0] d, output reg [7:0] hit);
  genvar i;
  for (i = 0; i < 8; i++) begin : g
    always_ff @(posedge clk) hit[i] <= (d == pat[i +: 4]);
  end
endmodule
module t(input clk, input [3:0] d, output [7:0] hit);
  win u(.clk(clk), .pat(8'hA5), .d(d), .hit(hit));
endmodule
// ==win_loop
module win(input clk, input [7:0] pat, input [3:0] d, output reg [7:0] hit);
  always_ff @(posedge clk) begin hit <= 0; for (int i = 0; i < 8; i++) if (d == pat[i +: 4]) hit[i] <= 1'b1; end
endmodule
module t(input clk, input [3:0] d, output [7:0] hit);
  win u(.clk(clk), .pat(8'hA5), .d(d), .hit(hit));
endmodule
// ==win_pin
module cmp(input [3:0] a, b, output y); assign y = a == b; endmodule
module win(input [7:0] pat, input [3:0] d, output [7:0] hit);
  genvar i;
  for (i = 0; i < 8; i++) begin : g cmp c(.a(d), .b(pat[i +: 4]), .y(hit[i])); end
endmodule
module t(input [3:0] d, output [7:0] hit);
  win u(.pat(8'hA5), .d(d), .hit(hit));
endmodule
// ==div_if
module duty(input clk, input [7:0] num, den, input [7:0] cnt, output reg pwm);
  always_ff @(posedge clk) if (den / den == cnt[0]) pwm <= 1; else pwm <= 0;
endmodule
module t(input clk, input [7:0] num, cnt, output pwm);
  duty u(clk, num, 8'd0, cnt, pwm);
endmodule
// ==case_sel
module dec(input [9:0] k, input [7:0] d, output reg [7:0] q);
  parameter P = 1;
  always_comb case (k[P*4 +: 8]) 8'h2a: q = d; default: q = 0; endcase
endmodule
module t(input [7:0] d, output [7:0] q);
  dec u(10'h2a5, d, q);
endmodule
