module t(input clk, input [1:0] s, input [7:0] a, output logic [7:0] y, output logic z, output logic [1:0] z2);
  logic [7:0] r; logic c;
  always_comb begin
    case (s) 0: r = a; 1: r = ~a; 2: r = a + 1; 3: r = a - 1; endcase
    if (r == 0) z = 1; else z = 0;
    case (s) 0: c = a[0]; 1: c = a[1]; 2: c = a[2]; 3: c = 0; endcase
    y = r; if (c) y = y ^ 8'h55;
    z2 = {c, r[0]};
  end
endmodule
