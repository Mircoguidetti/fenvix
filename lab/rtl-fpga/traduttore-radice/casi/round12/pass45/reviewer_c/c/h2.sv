module h2f(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [31:0] y, output logic [7:0] z); always_ff @(posedge clk) begin z<=w[1]; y<=32'(w)>>>s; end endmodule
module h2c(input logic clk, input logic signed [3:0][7:0] w, output logic y, output logic [7:0] z); always_ff @(posedge clk) begin z<=w[1]; y<=32'(w)<32'sd5; end endmodule
module h2a(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [31:0] y, output logic [7:0] z); always_ff @(posedge clk) begin z<=w[1]; y<=32'(w>>>s); end endmodule
module h2d(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [39:0] y, output logic [7:0] z); always_ff @(posedge clk) begin z<=w[1]; y<=40'(w>>>s); end endmodule
module h2e(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [39:0] y, output logic [7:0] z); always_ff @(posedge clk) begin z<=w[1]; y<=w>>>s; end endmodule
