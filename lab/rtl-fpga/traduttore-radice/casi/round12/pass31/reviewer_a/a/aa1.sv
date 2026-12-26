module t(input clk, input [31:0] a, b, output logic [7:0] y, output logic z, output logic [31:0] mx);
  logic [1:0] r;
  always_comb begin
    if (a < b) r = 0; else if (a == b) r = 1; else if (a > b) r = 2;
    y = r; if (r[1]) y = y + 4; 
    if (a >= b) mx = a; if (a < b) mx = b;
    z = mx == a;
  end
endmodule
