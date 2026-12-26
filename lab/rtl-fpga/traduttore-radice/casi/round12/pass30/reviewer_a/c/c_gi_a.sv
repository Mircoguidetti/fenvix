module c_gi_a(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [7:0] P = 8'h31;
  generate if (P[9:4] == 3) begin always @(posedge clk) y <= a; end else begin always @(posedge clk) y <= ~a; end endgenerate
endmodule
