module x07(input logic clk, input logic [7:0] a, b, output logic [7:0] y); always_ff @(posedge clk) begin : p static logic [7:0] c = 8'd7; c = c + a; y <= c ^ b; end
endmodule
