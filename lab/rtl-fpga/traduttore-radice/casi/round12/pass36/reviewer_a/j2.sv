module c(input logic clk, input logic [7:0] a[2], output logic [7:0] o[2]); always_ff @(posedge clk) begin o[0]<=a[1]; o[1]<=a[0]; end endmodule
module j2(input logic clk, input logic [7:0] a[4][2], output logic [7:0] q[4][2]); c u[4](.clk,.a(a),.o(q)); endmodule
