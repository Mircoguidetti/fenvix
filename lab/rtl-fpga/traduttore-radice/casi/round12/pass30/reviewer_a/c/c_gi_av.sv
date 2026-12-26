module c_gi_av(input clk, input [7:0] a, output logic [7:0] y);
  typedef enum logic [1:0] {E0 = 2'b00, E1 = 2'b1x} T;
  generate if (E1 == 2'b1x) begin always @(posedge clk) y <= a; end else begin always @(posedge clk) y <= ~a; end endgenerate
endmodule
