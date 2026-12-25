module parts_add(input logic [3:0] i, output logic [3:0] o); assign o = i + 4'd5; endmodule
module parts_instance(input logic clk, input logic c, input logic [7:0] a, b, output logic [7:0] x);
  parts_add u(.i(a[3:0]), .o(x[3:0]));
  always_comb begin x[7:4] = b[3:0]; if (c) x[7:4] = x[3:0] + 4'd1; end
endmodule
