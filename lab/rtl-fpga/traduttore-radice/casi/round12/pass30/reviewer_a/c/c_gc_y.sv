module c_gc_y(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] X = 4'b10x0;
  generate case (1'b1) ($isunknown(X)): begin always @(posedge clk) y <= a; end default: begin always @(posedge clk) y <= ~a; end endcase endgenerate
endmodule
