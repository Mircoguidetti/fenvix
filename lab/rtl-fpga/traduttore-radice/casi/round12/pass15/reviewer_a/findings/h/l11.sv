module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); wire [7:0] w = a; always @(posedge clk) begin o <= w; end always @(w) $display(w); endmodule
