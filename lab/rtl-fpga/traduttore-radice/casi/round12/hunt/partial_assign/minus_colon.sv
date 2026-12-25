module minus_colon(input clk, input [3:0] i, input [31:0] d, output [3:0] a, output logic [0:15] r, output [2:0] b);
  assign a = d[{1'b0, i} + 5'd3 -: 4];
  always_ff @(posedge clk) begin r <= d[15:0]; if (i < 13) r[i +: 3] <= d[18:16]; end
  assign b = i > 2 ? r[i -: 3] : 3'd0;
endmodule
