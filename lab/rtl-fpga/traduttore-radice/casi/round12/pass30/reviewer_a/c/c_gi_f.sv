module c_gi_f(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [7:0] P = 8'h31;
  generate if ((P[7:0] ^ 8'b1x) != 0) begin always @(posedge clk) y <= a; end else begin always @(posedge clk) y <= ~a; end endgenerate
endmodule
