module t(input clk, input [31:0] a, input [2:0] k1, output logic [15:0] o3);
  always_comb begin o3 = 0; casez (a[31:28]) 4'd3: o3 = a[a[4:0] +: 8]; default: o3 = 1; endcase end
endmodule
