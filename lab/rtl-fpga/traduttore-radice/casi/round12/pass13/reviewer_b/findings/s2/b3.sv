module b3(input clk, input signed [7:0] a, b, output logic signed [7:0] q, output logic signed [15:0] r, output logic [7:0] s); 
 always_ff @(posedge clk) begin q <= a / b; r <= a % b; s <= a ** b[1:0]; end endmodule
