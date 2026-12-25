module md13(input clk, input [7:0] a, b, output logic [7:0] y);
 logic [7:0] w; always @* w = a & b; always @(posedge clk) w <= 0;
 always_ff @(posedge clk) y <= y + w;
endmodule
