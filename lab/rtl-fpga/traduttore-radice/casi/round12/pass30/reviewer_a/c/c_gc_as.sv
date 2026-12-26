module c_gc_as(input clk, input [7:0] a, output logic [7:0] y);
  function automatic logic g(input int k); logic [2:0] v; v = 3'b101; return v[k]; endfunction
  generate case (1'b1) (g(3)): begin always @(posedge clk) y <= a; end default: begin always @(posedge clk) y <= ~a; end endcase endgenerate
endmodule
