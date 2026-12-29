module t(input logic clk, input logic s, input logic signed [31:0] a, b, input logic signed [63:0] c, d, input logic signed [15:0] e, f, output logic signed [31:0] y, z, output logic signed [63:0] v, w, output logic signed [15:0] g, h);
 wire signed [31:0] a1 = s ? 32'h8000_0000 : a, b1 = s ? '1 : b; wire signed [63:0] c1 = s ? 64'h8000_0000_0000_0000 : c, d1 = s ? '1 : d; wire signed [15:0] e1 = s ? 16'h8000 : e, f1 = s ? '1 : f;
 always_ff @(posedge clk) begin y <= a1/b1; z <= a1%b1; v <= c1/d1; w <= c1%d1; g <= e1/f1; h <= e1%f1; end
endmodule
