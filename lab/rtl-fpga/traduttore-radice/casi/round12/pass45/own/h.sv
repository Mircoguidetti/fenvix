module q1(input logic clk, input logic signed [3:0][7:0] w, output logic y, output logic [7:0] z); always_ff @(posedge clk) begin z<=w[1]; y<=32'(w)<32'sd5; end endmodule
module q2(input logic clk, input logic signed [3:0][7:0] w, output logic y, output logic [7:0] z); always_ff @(posedge clk) begin y<=(32'(w)+32'sd1)<32'sd5; z<=w[1]; end endmodule
module q3(input logic clk, input logic signed [3:0][7:0] w, output logic signed [31:0] y, output logic [7:0] z); always_ff @(posedge clk) begin z<=w[1]; y<=32'(w)>>>4; end endmodule
module q4(input logic clk, input logic signed [3:0][7:0] w, output logic signed [39:0] y, output logic [7:0] z); always_ff @(posedge clk) begin z<=w[1]; y<=40'(w); end endmodule
module q5(input logic clk, input logic signed [3:0][7:0] w, output logic signed [31:0] y, output logic [7:0] z); always_ff @(posedge clk) begin z<=w[1]; y<=32'(w)/32'sd3; end endmodule
