module f_output_alias(input clk, input [7:0] a, output logic [7:0] x, y);
  task automatic t(input [7:0] i, output [7:0] o1, inout [7:0] o2); o1 = i + 1; o2 = o2 ^ o1; o1 = o2; endtask
  always_ff @(posedge clk) begin t(a, x, y); t(x, x, x); t(y, y, x); end
endmodule
