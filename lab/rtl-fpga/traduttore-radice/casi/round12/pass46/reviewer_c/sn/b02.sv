module b02m(input logic clk, input logic v, output logic e); always_ff @(posedge clk) e <= v & e; endmodule
module b02s(input logic clk, input logic v, output logic q); always_ff @(posedge clk) q <= ~v; endmodule bind b02s b02m chk(.clk(clk), .v(q), .e());
module b02(input logic clk, input logic v, output logic q); b02s u(.*); endmodule
