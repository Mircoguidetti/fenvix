 module s28(input logic clk, rst_n, input logic [3:0] c, input logic [7:0] a, b, output logic [7:0] q); logic [1:0] s; always_ff @(posedge clk) {s, q} <= {a[1:0], s, a[7:2]}; endmodule
