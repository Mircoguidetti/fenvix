module ee13(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] w); wire rst_n = 0; 
 always @(posedge clk or negedge rst_n) if (!rst_n) begin y <= 8'h55; w <= 1; end else begin y <= a; w <= y; end endmodule
