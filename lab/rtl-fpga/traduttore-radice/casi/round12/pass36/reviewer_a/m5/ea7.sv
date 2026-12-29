module ea7(input logic clk, input logic [2:0] a, b, output logic [31:0] q, output logic [7:0] r); always_ff @(posedge clk) begin q<=a**b; r<=2**a; end endmodule
