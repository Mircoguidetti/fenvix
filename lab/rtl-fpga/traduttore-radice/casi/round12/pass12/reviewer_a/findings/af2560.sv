module af2560(input clk, input en, input [7:0] px, output logic [7:0] q);
 logic [7:0] line [0:2559]; // line buffer as a shift register
 always_ff @(posedge clk) if (en) begin line[0] <= px; for (int i=1;i<2560;i++) line[i] <= line[i-1]; q <= line[2559] / line[2558]; end
endmodule
