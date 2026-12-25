module nba_dyn_lanes(input clk, input [2:0] i, j, input [7:0] d, e, output logic [63:0] q);
  always_ff @(posedge clk) begin q[8*i +: 8] <= d; q[8*j +: 4] <= e[3:0]; end
endmodule
