module n5(input logic clk, rst_n, input logic signed [7:0] a, b, input logic [7:0] c, output logic signed [15:0] p1, p2, p3, output logic [15:0] p4, output logic signed [8:0] s, output logic signed [7:0] r, output logic g);
  always_ff @(posedge clk) begin p1 <= a * b; p2 <= a * $signed({1'b0,c}); p3 <= a * c; p4 <= {a} * {c}; s <= a - b; r <= (a + b + 1) >>> 1; g <= a > c; end
endmodule
