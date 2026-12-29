module l3(input clk, input [7:0][11:0] d, input [7:0] en, output logic [14:0] s, output logic [11:0] m); // adder tree and max tree in arrays
 wire [14:0] t [15]; wire [11:0] x [15]; 
 for (genvar i = 0; i < 8; i++) begin assign t[7+i] = en[i] ? {3'b0, d[i]} : 0; assign x[7+i] = d[i] & {12{en[i]}}; end
 for (genvar i = 0; i < 7; i++) begin assign t[i] = t[2*i+1] + t[2*i+2]; assign x[i] = x[2*i+1] > x[2*i+2] ? x[2*i+1] : x[2*i+2]; end
 always_ff @(posedge clk) begin s <= t[0]; m <= x[0]; end
endmodule
