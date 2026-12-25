module b2(input clk, input [7:0] a, b, input [4:0] s, input [31:0] x, output logic [7:0] y);
 logic [7:0] m [4];
 always_ff @(posedge clk) begin y <= a + b; end
 always_ff @(posedge clk) begin
   if (((~32'(a != b)) >> s) > x) $display("late");
 end
endmodule
