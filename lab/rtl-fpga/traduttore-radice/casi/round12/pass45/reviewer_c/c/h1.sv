// top h1a
// top h1b
// top h1c
// top h1f
// top h1g
// top h1h
// top h1i
// top h1j
module h1a(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [31:0] y, output logic [7:0] z); always_ff @(posedge clk) begin y<=32'(w>>>s); z<=w[1]; end endmodule
module h1b(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [31:0] y, output logic [7:0] z); always_ff @(posedge clk) begin y<=32'(w/32'sd3); z<=w[1]; end endmodule
module h1c(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic y, output logic [7:0] z); always_ff @(posedge clk) begin y<=32'(w)<32'sd5; z<=w[1]; end endmodule
module h1f(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [31:0] y, output logic [7:0] z); logic signed [31:0] t; assign t=32'(w); always_ff @(posedge clk) begin y<=32'(w)>>>s; z<=w[1]; end endmodule
module h1g(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [31:0] y, output logic [7:0] z); always_ff @(posedge clk) begin y<=32'(w*2>>>s); z<=w[1]; end endmodule
module h1h(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [31:0] y, output logic [7:0] z); typedef logic [31:0] u; always_ff @(posedge clk) begin y<=u'(w>>>s); z<=w[1]; end endmodule
module h1i(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [31:0] y, output logic [7:0] z); always_ff @(posedge clk) begin y<=32'(w>>>4); z<=w[1]; end endmodule
module h1j(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [31:0] y, output logic [7:0] z); always_ff @(posedge clk) begin y<=32'(s[0]?w>>>2:w); z<=w[1]; end endmodule
