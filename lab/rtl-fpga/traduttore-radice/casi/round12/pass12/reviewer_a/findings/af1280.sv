module af1280(input clk, input en, input [7:0] px, output logic [7:0] q);
 logic [7:0] line [0:1279]; // line buffer as a shift register
 always_ff @(posedge clk) if (en) begin line[0] <= px; for (int i=1;i<1280;i++) line[i] <= line[i-1]; q <= line[1279] / line[1278]; end
endmodule
