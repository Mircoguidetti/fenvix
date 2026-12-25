module sb(input clk, input [7:0] d, output logic [7:0] q_1); logic [7:0] q; always @(posedge clk) begin q = d; q_1 <= q; end endmodule
module n2(input clk, input [7:0] a, b, output logic [7:0] y, output logic [7:0] z);
 logic [7:0] u_1, u; sb u_2(clk, a, u_1); 
 always @(posedge clk) begin u = a ^ b; end
 always @(posedge clk) begin y <= u; z <= u_1; end
 always @(posedge clk) if (b[0]) u = b;
endmodule
