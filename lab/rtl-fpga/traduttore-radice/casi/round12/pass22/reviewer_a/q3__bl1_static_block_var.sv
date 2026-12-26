// bl1 static block var
module t(input clk, input [7:0] a, output logic [7:0] g, h); always_ff @(posedge clk) begin : b reg [7:0] c; if (a[0]) c = a; g <= c; end logic [7:0] c = 0; always_ff @(posedge clk) if (a[0]) begin c = a; h <= a; end else h <= c; endmodule
