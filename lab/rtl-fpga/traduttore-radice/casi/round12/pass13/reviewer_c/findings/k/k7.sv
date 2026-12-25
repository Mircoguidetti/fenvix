module k7s(output logic [3:0] o [2]); assign o[0] = 4'd1; assign o[1] = 4'd2; endmodule
module k7(input clk, input [3:0] a, output logic [3:0] q);
  logic [3:0] w [2]; k7s u(w); always_ff @(posedge clk) q <= w[a[0]];
endmodule
