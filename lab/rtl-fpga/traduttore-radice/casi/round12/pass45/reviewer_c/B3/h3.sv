module h3a(input logic clk, input logic signed [3:0][7:0] w, output logic signed [39:0] y, output logic [7:0] z); always_ff @(posedge clk) begin y<=40'(w); z<=w[1]; end endmodule
module h3b(input logic clk, input logic signed [3:0][7:0] w, output logic y, output logic [7:0] z); always_ff @(posedge clk) begin y<=40'(w)<40'sd5; z<=w[1]; end endmodule
module h3c(input logic clk, input logic signed [3:0][7:0] w, output logic y, output logic [7:0] z); always_ff @(posedge clk) begin y<=32'(w)<32'sd5; z<=w[1]; end endmodule
module h3d(input logic clk, input logic signed [3:0][7:0] w, output logic signed [31:0] y, output logic [7:0] z); always_ff @(posedge clk) begin y<=32'(w)>>>4; z<=w[1]; end endmodule
