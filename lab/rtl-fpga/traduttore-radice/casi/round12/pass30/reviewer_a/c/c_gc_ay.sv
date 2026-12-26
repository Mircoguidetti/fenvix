module c_gc_ay(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] X = 4'b10x0;
  generate case (1'b1) (int'(X) == 8): begin always @(posedge clk) y <= a; end default: begin always @(posedge clk) y <= ~a; end endcase endgenerate
endmodule
