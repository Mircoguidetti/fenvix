module t(input clk, input [31:0] a, input [2:0] k1, output logic [15:0] o3);
  always_comb begin o3 = 0; casez (a[7:0]) a[8:1]: o3 = (a[a[2:0] +: 8] + k1); default: o3 = a[a[4:0] +: 8]; endcase end
endmodule
