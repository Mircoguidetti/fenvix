module c_gc_c(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [7:0] P = 8'h31;
  generate case (1'b1) (!P[8]): begin always @(posedge clk) y <= a; end default: begin always @(posedge clk) y <= ~a; end endcase endgenerate
endmodule
