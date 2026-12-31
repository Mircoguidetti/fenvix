
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_ff @(posedge clk) y <= {$rose(en), $fell(en), $stable(a), $past(a[7:0], 2)};
endmodule
