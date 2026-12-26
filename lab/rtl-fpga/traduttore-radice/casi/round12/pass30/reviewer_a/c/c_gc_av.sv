module c_gc_av(input clk, input [7:0] a, output logic [7:0] y);
  typedef enum logic [1:0] {E0 = 2'b00, E1 = 2'b1x} T;
  generate case (1'b1) (E1 == 2'b1x): begin always @(posedge clk) y <= a; end default: begin always @(posedge clk) y <= ~a; end endcase endgenerate
endmodule
