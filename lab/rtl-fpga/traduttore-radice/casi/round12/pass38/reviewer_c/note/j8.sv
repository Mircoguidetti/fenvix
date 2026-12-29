module j8(input logic clk, input logic [31:0] a, input logic [2:0] s, input logic [7:0] l, output logic [31:0] y); logic [31:0] w; always_comb begin w = (a / {24'h0,l}) * 5; y = w; end endmodule
