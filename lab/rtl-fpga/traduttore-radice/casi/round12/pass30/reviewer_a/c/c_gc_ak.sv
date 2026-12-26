module c_gc_ak(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] X = 4'b10x0;
  generate case (1'b1) (2'(X>>2) == 2): begin always @(posedge clk) y <= a; end default: begin always @(posedge clk) y <= ~a; end endcase endgenerate
endmodule
