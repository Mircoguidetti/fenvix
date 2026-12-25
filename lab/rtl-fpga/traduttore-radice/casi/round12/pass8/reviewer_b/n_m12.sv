module t(input clk, input d, input [7:0] a, output logic [7:0] q, output logic [7:0] w);
 initial q=8'h3; always_ff @(posedge clk) begin q<=a; if (d) begin force_ : begin q<=~a; end end end
 always @(posedge clk) begin if (a[0]) assign w=a; else deassign w; end
endmodule
