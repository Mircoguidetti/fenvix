module t(input clk, input [1:0] s, input [7:0] a, output logic y, output logic z);
  logic c;
  always_comb begin
    case (s) 0: c = a[0]; 1: c = a[1]; 2: c = 0; endcase
    y = c | a[3]; 
    if (c) z = 1; else z = a[4];
  end
endmodule
