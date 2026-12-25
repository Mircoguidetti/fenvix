module f_ref(input clk, input [7:0] a, output logic [7:0] q);
  task automatic inc(ref logic [7:0] x, input [7:0] y); x = x + y; x = x ^ (y << 1); endtask
  always @(posedge clk) begin inc(q, a); inc(q, q); end
endmodule
