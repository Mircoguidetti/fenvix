module ee12(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] w); parameter int N = 0; wire r = N < 1; 
 always @(posedge clk or posedge r) if (r) begin y <= 0; w <= 0; end else begin y <= a; w <= y; end endmodule
