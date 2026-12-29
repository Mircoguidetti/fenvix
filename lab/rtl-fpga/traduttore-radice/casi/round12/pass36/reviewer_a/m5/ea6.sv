module ea6(input logic clk, input logic signed [127:0] a, input logic [7:0] s, output logic signed [127:0] q, r); always_ff @(posedge clk) begin q<=a>>>s; r<=a<<<s; end endmodule
