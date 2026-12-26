module c_gi_x(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] X = 4'b10x0;
  generate if ($countones(X) == 1) begin always @(posedge clk) y <= a; end else begin always @(posedge clk) y <= ~a; end endgenerate
endmodule
