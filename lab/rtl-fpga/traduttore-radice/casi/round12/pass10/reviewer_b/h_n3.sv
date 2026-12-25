module n3(input clk, input [7:0] a, b, c, input [2:0] s, output logic [8:0] o, output logic [7:0] q[2]);
 logic [7:0] m [8]; always_ff @(posedge clk) m[s] <= a; localparam int W = 4;
 for (genvar g=0; g<2; g++) begin : u wire [7:0] dv = 8'(g+1); assign q[g] = b / dv; end
 assign o = {1'b1, m[s] - c} >> 1;
endmodule
