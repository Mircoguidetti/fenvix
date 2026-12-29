module sb(input logic clk, input logic [7:0] a[2], output logic [7:0] y[2]); always_ff @(posedge clk) y<=a; endmodule
module ba3(input logic clk, input logic [7:0] a[4], output logic [7:0] q[4]); sb u(.clk,.a(a[0:1]),.y(q[2:3])); sb v(.clk,.a(a[2:3]),.y(q[0:1])); endmodule
