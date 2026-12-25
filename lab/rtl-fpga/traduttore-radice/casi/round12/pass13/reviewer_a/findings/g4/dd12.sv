module dd12(input clk, input [3:0] a, output logic [3:0] q, output logic [3:0] z); 
 logic g; always_ff @(posedge clk) begin g = 0; if (a[0]) g = 1; if (a[1]) g = 0; q <= a; end
 always_ff @(posedge g) z <= z + 1;
endmodule
