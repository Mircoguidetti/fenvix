module q19(input logic clk, input logic [63:0] d, input logic [5:0] s, output logic [63:0] y, z); always_ff @(posedge clk) begin y <= (d << s) | (d >> (64 - s)); z <= {d, d} >> s; end endmodule
