module cmp(input [3:0] a, b, output y); assign y = a == b; endmodule
module win(input [7:0] pat, input [3:0] d, output [7:0] hit);
  genvar i;
  for (i = 0; i < 8; i++) begin : g cmp c(.a(d), .b(pat[i +: 4]), .y(hit[i])); end
endmodule
module t(input [3:0] d, output [7:0] hit);
  win u(.pat(8'hA5), .d(d), .hit(hit));
endmodule
