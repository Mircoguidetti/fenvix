module t(input clk, input [1:0] s, input [7:0] a, output logic y, output logic z);
  logic c;
  always_latch begin
    if (s[0]) c = a[0] & c; 
    if (s == 1) c = a[2]; else if (s == 3) c = 1; 
  end
  assign y = c;
  always_latch if (!clk) z = a[7] & (z | a[5]);
endmodule
