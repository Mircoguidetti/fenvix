module nba_overlap(input clk, input [4:0] i, input [7:0] d, output logic [31:0] q);
  always_ff @(posedge clk) begin q <= {q[30:0], d[0]}; q[i -: 3] <= d[2:0]; q[3:0] <= d[7:4]; end
endmodule
