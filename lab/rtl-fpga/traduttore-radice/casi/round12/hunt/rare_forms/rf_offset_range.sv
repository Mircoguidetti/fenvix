module rf_offset_range(input clk, input [18:11] a, input [2:0] i, output logic [3:0] q, output logic [30:23] r);
  assign q = a[11 + i[1:0] +: 4]; always_ff @(posedge clk) begin r[23 + i[1:0] +: 4] <= a[14:11]; r[30 - i[0] -: 2] <= a[18:17]; end
endmodule
