module w1(input logic clk, input logic en, input logic [7:0] a, output logic ck_o, output logic [7:0] q);
 logic e; always_ff @(posedge clk) begin e<=en; q<=a; end assign ck_o = clk & e;
endmodule
